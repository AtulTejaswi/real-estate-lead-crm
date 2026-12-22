#!/usr/bin/env bash
# Secret-scan gate (Phase 1 acceptance test: CI must fail on a planted secret).
#
# Test 1: writes a fake GitHub token into a temporary folder and proves that
#         gitleaks fails (non-zero exit) and reports the leak.
# Test 2: scans the repository git history with the same configuration and
#         proves that it passes (zero exit).
#
# Requires gitleaks v8.30.1 on PATH, or set GITLEAKS_BIN to the binary path.
# The fake token is generated at run time so no secret-like text is stored here.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG="$REPO_ROOT/.gitleaks.toml"

GITLEAKS="${GITLEAKS_BIN:-}"
if [ -z "$GITLEAKS" ]; then
  GITLEAKS="$(command -v gitleaks || true)"
fi
if [ -z "$GITLEAKS" ] || [ ! -x "$GITLEAKS" ]; then
  echo "FAIL: gitleaks not found. Install gitleaks v8.30.1 on PATH or set GITLEAKS_BIN." >&2
  exit 2
fi

PYTHON_BIN="$(command -v python3 || command -v python || true)"
if [ -z "$PYTHON_BIN" ]; then
  echo "FAIL: Python 3 is needed to generate the fake token." >&2
  exit 2
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# --- Test 1: planted secret must be detected ---------------------------------
PLANTED_TOKEN="ghp_$("$PYTHON_BIN" -c "import secrets,string;print(''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range(36)))")"
mkdir -p "$TMP_DIR/planted"
printf 'github_token = "%s"\n' "$PLANTED_TOKEN" > "$TMP_DIR/planted/config.txt"

set +e
"$GITLEAKS" dir "$TMP_DIR/planted" --config "$CONFIG" --no-banner --redact --exit-code 1 >"$TMP_DIR/planted.log" 2>&1
PLANTED_EXIT=$?
set -e
if [ "$PLANTED_EXIT" -eq 0 ]; then
  echo "FAIL: planted secret was not detected." >&2
  cat "$TMP_DIR/planted.log" >&2
  exit 1
fi
# A non-zero exit alone is not enough: gitleaks must have reported the leak, not failed to run.
if ! grep -q "leaks found" "$TMP_DIR/planted.log"; then
  echo "FAIL: gitleaks exited with $PLANTED_EXIT without reporting a leak (check setup/config)." >&2
  cat "$TMP_DIR/planted.log" >&2
  exit 1
fi
echo "OK: planted secret detected (gitleaks exit code $PLANTED_EXIT, as expected)."

# --- Test 2: repository history must be clean --------------------------------
if ! git -C "$REPO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  echo "FAIL: $REPO_ROOT is not a git repository; cannot scan history." >&2
  exit 1
fi
if "$GITLEAKS" git "$REPO_ROOT" --config "$CONFIG" --no-banner --redact --exit-code 1; then
  echo "OK: repository secret scan passed."
else
  echo "FAIL: repository secret scan found a secret." >&2
  exit 1
fi
