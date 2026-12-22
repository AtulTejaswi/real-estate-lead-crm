#!/usr/bin/env python3
"""Generate web CSS custom properties and Flutter token constants from design/tokens.json.

Usage:
  python design/generate_tokens.py          # write generated files
  python design/generate_tokens.py --check  # fail if generated files are missing or out of date (CI)

Outputs (generated, do not edit by hand):
  web/src/styles/generated/tokens.css
  mobile/lib/core/theme/tokens.dart

No third-party dependencies. Python 3.10+.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parent
SRC = ROOT / "tokens.json"
CSS_OUT = REPO / "web" / "src" / "styles" / "generated" / "tokens.css"
DART_OUT = REPO / "mobile" / "lib" / "core" / "theme" / "tokens.dart"


def kebab(name: str) -> str:
    name = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", name)
    return name.replace("_", "-").lower()


def css_vars(obj, prefix: str, lines: list[str]) -> None:
    if isinstance(obj, dict):
        for key, value in obj.items():
            if key.startswith("$"):
                continue
            if isinstance(value, dict):
                css_vars(value, f"{prefix}-{kebab(str(key))}", lines)
            elif isinstance(value, (int, float)):
                unit = "px" if isinstance(value, (int, float)) and prefix.split("-")[0] in {
                    "spacing", "radius", "size", "breakpoint"
                } else ""
                lines.append(f"  --{prefix}-{kebab(str(key))}: {value}{unit};")
            elif isinstance(value, str):
                lines.append(f"  --{prefix}-{kebab(str(key))}: {value};")


def build_css(tokens: dict) -> str:
    lines = [
        "/* GENERATED from design/tokens.json by design/generate_tokens.py. Do not edit. */",
        ":root {",
        "  --font-family: " + tokens["typography"]["family"] + ";",
        "  --font-feature-settings: " + tokens["meta"]["fontFeatureSettings"] + ";",
    ]
    for group in ("color", "spacing", "radius", "size", "breakpoint", "elevation", "motion"):
        css_vars(tokens[group], group, lines)
    for name, spec in tokens["typography"]["scale"].items():
        lines.append(f"  --type-{name}-size: {spec['size']}px;")
        lines.append(f"  --type-{name}-line-height: {spec['lineHeight']}px;")
        lines.append(f"  --type-{name}-weight: {spec['weight']};")
    lines.append("}")
    return "\n".join(lines) + "\n"


def build_dart(tokens: dict) -> str:
    out = [
        "// GENERATED from design/tokens.json by design/generate_tokens.py. Do not edit.",
        "// Plain constants only; the Flutter ThemeData mapping is in app_theme.dart.",
        "// ignore_for_file: constant_identifier_names",
        "",
        "import 'dart:ui' show Color, FontWeight;",
        "",
        "class DesignTokens {",
        "  DesignTokens._();",
        "",
    ]
    for name, spec in tokens["typography"]["scale"].items():
        out.append(f"  static const double type_{name}_size = {spec['size']};")
        out.append(f"  static const double type_{name}_lineHeight = {spec['lineHeight']};")
        out.append(f"  static const FontWeight type_{name}_weight = FontWeight.w{spec['weight']};")
    out.append("")
    for key, value in tokens["typography"]["weights"].items():
        out.append(f"  static const FontWeight typography_weights_{key} = FontWeight.w{value};")
    out.append("")
    for group, values in tokens["color"].items():
        for key, value in values.items():
            if isinstance(value, str) and value.startswith("#"):
                argb = "0xFF" + value.lstrip("#").upper()
                name = f"color_{kebab(group).replace('-', '_')}_{kebab(key).replace('-', '_')}"
                out.append(f"  static const Color {name} = Color({argb});")
    out.append("")
    for group in ("spacing", "radius", "size", "breakpoint"):
        for key, value in tokens[group].items():
            name = f"{kebab(group).replace('-', '_')}_{kebab(key).replace('-', '_')}"
            out.append(f"  static const double {name} = {value};")
    out.append("")
    for key, value in tokens["motion"].items():
        if isinstance(value, (int, float)):
            out.append(f"  static const int motion_{key}Ms = {value};")
    out.append("}")
    return "\n".join(out) + "\n"


def main() -> int:
    check = "--check" in sys.argv[1:]
    tokens = json.loads(SRC.read_text(encoding="utf-8"))
    outputs = {CSS_OUT: build_css(tokens), DART_OUT: build_dart(tokens)}
    if check:
        stale = []
        for path, expected in outputs.items():
            actual = path.read_text(encoding="utf-8") if path.exists() else None
            if actual != expected:
                stale.append(str(path.relative_to(REPO)))
        if stale:
            print("Generated token files are missing or out of date: " + ", ".join(stale))
            print("Run: python design/generate_tokens.py")
            return 1
        print("OK: generated token files are up to date")
        return 0
    for path, content in outputs.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
        print(f"Wrote {path.relative_to(REPO)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
