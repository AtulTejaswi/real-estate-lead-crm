#!/usr/bin/env python3
"""Licence gate for installed web dependencies (plan section 2.2 licence rule).

Reads every package in web/node_modules (including nested node_modules) and classifies
the declared licence:
  ALLOWED  - MIT, Apache-2.0, BSD, ISC, PostgreSQL and similar permissive licences.
  REVIEW   - MPL, LGPL, EPL, CC-BY, Python-2.0, Artistic-2.0: reported for the
             dependency register; not a failure by itself, must be reviewed before release.
  FORBIDDEN- AGPL, GPL, SSPL, BUSL, Commons Clause, UNLICENSED: always a failure.
  UNKNOWN  - missing or unrecognised licence text: always a failure.

Exit code 1 when any FORBIDDEN or UNKNOWN package is found.
The register is docs/requirements/dependency-register.md.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ALLOWED = {
    "MIT",
    "MIT-0",
    "MITNFA",
    "Apache-2.0",
    "Apache-1.1",
    "BSD-2-Clause",
    "BSD-3-Clause",
    "BSD-4-Clause",
    "ISC",
    "0BSD",
    "PostgreSQL",
    "CC0-1.0",
    "Unlicense",
    "Zlib",
    "BlueOak-1.0.0",
    "WTFPL",
}
REVIEW_PREFIXES = ("MPL-", "EPL-", "LGPL-", "CC-BY-", "Python-", "Artistic-")
FORBIDDEN_PREFIXES = ("AGPL-", "GPL-", "SSPL-", "BUSL-", "Commons-Clause")
FORBIDDEN_EXACT = {
    "UNLICENSED",
    "SSPL-1.0",
    "BUSL-1.1",
    "Commons-Clause",
    "Elastic-2.0",
    "PolyForm-Noncommercial-1.0.0",
    "AGPL-3.0",
    "AGPL-3.0-only",
    "AGPL-3.0-or-later",
    "GPL-2.0",
    "GPL-3.0",
}


def tokenize(expr: str) -> list[str]:
    return [t for t in re.split(r"[\s()]+", expr) if t and t.upper() not in ("AND", "OR", "WITH")]


def classify(license_text: str) -> tuple[str, str]:
    """Return (category, detail) for one licence expression."""
    if not license_text or not license_text.strip():
        return "UNKNOWN", "no licence field"
    parts = tokenize(license_text)
    has_or = " OR " in license_text.upper()
    allowed = {a.lower() for a in ALLOWED}
    forbidden_exact = {f.lower() for f in FORBIDDEN_EXACT}
    forbidden_prefixes = tuple(p.lower() for p in FORBIDDEN_PREFIXES)
    review_prefixes = tuple(p.lower() for p in REVIEW_PREFIXES)
    cats = []
    for part in parts:
        token = part.lower().rstrip("+")
        if token in allowed:
            cats.append("ALLOWED")
        elif token in forbidden_exact or token.startswith(forbidden_prefixes):
            # AGPL/GPL/SSPL/BUSL prefixes. LGPL starts with "lgpl-", so it falls to REVIEW.
            cats.append("FORBIDDEN")
        elif token.startswith(review_prefixes):
            cats.append("REVIEW")
        else:
            cats.append("UNKNOWN")
    if "FORBIDDEN" in cats:
        return "FORBIDDEN", license_text
    if has_or and "ALLOWED" in cats:
        return "ALLOWED", license_text
    if "UNKNOWN" in cats:
        return "UNKNOWN", license_text
    if "REVIEW" in cats:
        return "REVIEW", license_text
    return "ALLOWED", license_text


def read_license(data: dict) -> str:
    lic = data.get("license")
    if isinstance(lic, str) and lic.strip():
        return lic.strip()
    if isinstance(lic, dict) and isinstance(lic.get("type"), str):
        return lic["type"].strip()
    lics = data.get("licenses")
    if isinstance(lics, list):
        names = [x.get("type", "") if isinstance(x, dict) else str(x) for x in lics]
        return " OR ".join(n for n in names if n)
    return ""


def iter_packages(node_modules: Path, prefix: str = ""):
    """Yield (display name, package.json path) for every package, including nested installs."""
    if not node_modules.is_dir():
        return
    for entry in sorted(node_modules.iterdir()):
        if not entry.is_dir() or entry.name.startswith("."):
            continue
        if entry.name.startswith("@"):
            scoped_dirs = [(f"{prefix}{entry.name}/{d.name}", d) for d in sorted(entry.iterdir()) if d.is_dir()]
        else:
            scoped_dirs = [(f"{prefix}{entry.name}", entry)]
        for name, pkg_dir in scoped_dirs:
            pkg = pkg_dir / "package.json"
            if pkg.is_file():
                yield name, pkg
            nested = pkg_dir / "node_modules"
            if nested.is_dir():
                yield from iter_packages(nested, prefix=f"{name}>")


def main() -> int:
    root = Path(__file__).resolve().parents[2]
    node_modules = root / "web" / "node_modules"
    if not node_modules.is_dir():
        print("FAIL: web/node_modules not found. Run 'npm ci' in web/ first.", file=sys.stderr)
        return 2

    counts = {"ALLOWED": 0, "REVIEW": 0, "FORBIDDEN": 0, "UNKNOWN": 0}
    review: list[str] = []
    bad: list[str] = []
    seen: set[Path] = set()
    for name, pkg_path in iter_packages(node_modules):
        resolved = pkg_path.resolve()
        if resolved in seen:
            continue
        seen.add(resolved)
        try:
            data = json.loads(pkg_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            bad.append(f"{name}: unreadable package.json ({exc})")
            counts["UNKNOWN"] += 1
            continue
        category, detail = classify(read_license(data))
        counts[category] += 1
        if category == "REVIEW":
            review.append(f"{name}: {detail}")
        elif category in ("FORBIDDEN", "UNKNOWN"):
            bad.append(f"{name}: {category} ({detail})")

    print(f"Web dependency licences: {sum(counts.values())} packages checked.")
    print("  allowed={ALLOWED} review={REVIEW} forbidden={FORBIDDEN} unknown={UNKNOWN}".format(**counts))
    if review:
        print("Review with the dependency register:")
        for line in review:
            print(f"  - {line}")
    if bad:
        print("Not allowed or unclear licences:", file=sys.stderr)
        for line in bad:
            print(f"  - {line}", file=sys.stderr)
        return 1
    print("OK: no forbidden or unclear licences in web dependencies.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
