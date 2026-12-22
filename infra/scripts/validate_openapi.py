#!/usr/bin/env python3
"""Validate contracts/openapi.yaml (Phase 0 draft).

Checks: valid YAML, OpenAPI 3.1.x, every $ref resolves, unique operationIds,
every operation has tags, summary and responses, no OpenAPI 3.0-only `nullable`.
Requires PyYAML. This covers structure only; api-contract tests start in Phase 2 with the first endpoints.

Usage: python infra/scripts/validate_openapi.py
"""
from __future__ import annotations

import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("PyYAML is required to validate the spec (pip install pyyaml).")

ROOT = Path(__file__).resolve().parents[2]
SPEC = ROOT / "contracts" / "openapi.yaml"
HTTP_METHODS = {"get", "post", "put", "patch", "delete", "options", "head", "trace"}


def walk(node):
    if isinstance(node, dict):
        for key, value in node.items():
            yield key, value
            yield from walk(value)
    elif isinstance(node, list):
        for item in node:
            yield from walk(item)


def resolve(doc, ref):
    if not ref.startswith("#/"):
        return None
    current = doc
    for part in ref[2:].split("/"):
        part = part.replace("~1", "/").replace("~0", "~")
        if isinstance(current, dict) and part in current:
            current = current[part]
        else:
            return None
    return current


def main() -> int:
    doc = yaml.safe_load(SPEC.read_text(encoding="utf-8"))
    errors = []
    warnings = []

    version = str(doc.get("openapi", ""))
    if not version.startswith("3.1"):
        errors.append(f"Expected OpenAPI 3.1.x, found '{version}'")

    refs = sorted({v for k, v in walk(doc) if k == "$ref" and isinstance(v, str)})
    missing = [r for r in refs if resolve(doc, r) is None]
    errors.extend(f"Unresolved $ref: {r}" for r in missing)

    nullable_hits = [v for k, v in walk(doc) if k == "nullable"]
    if nullable_hits:
        errors.append(f"Found {len(nullable_hits)} 'nullable' keyword(s); use type arrays in OpenAPI 3.1")

    operations = []
    for path, item in (doc.get("paths") or {}).items():
        if not isinstance(item, dict):
            continue
        for method, op in item.items():
            if method not in HTTP_METHODS or not isinstance(op, dict):
                continue
            operations.append((method.upper(), path, op))

    op_ids = [op.get("operationId") for _, _, op in operations]
    seen = set()
    for op_id in op_ids:
        if not op_id:
            errors.append("Operation without operationId")
        elif op_id in seen:
            errors.append(f"Duplicate operationId: {op_id}")
        seen.add(op_id)

    for method, path, op in operations:
        if not op.get("tags"):
            errors.append(f"{method} {path}: missing tags")
        if not op.get("summary"):
            errors.append(f"{method} {path}: missing summary")
        responses = op.get("responses") or {}
        if not responses:
            errors.append(f"{method} {path}: missing responses")
        is_public = op.get("security") == []
        if not is_public and "401" not in responses:
            errors.append(f"{method} {path}: protected operation without 401 response")

    public_ops = [(m, p) for m, p, op in operations if op.get("security") == []]
    used_tags = {t for _, _, op in operations for t in op.get("tags") or []}
    declared_tags = {t.get("name") for t in doc.get("tags") or []}
    for tag in sorted(used_tags - declared_tags):
        warnings.append(f"Tag used but not declared at top level: {tag}")

    print(f"Spec: {SPEC.relative_to(ROOT)} (OpenAPI {version})")
    print(f"Paths: {len(doc.get('paths') or {})}  Operations: {len(operations)}  Schemas: {len((doc.get('components') or {}).get('schemas') or {})}  Refs checked: {len(refs)}")
    print(f"Public operations ({len(public_ops)}): " + ", ".join(f"{m} {p}" for m, p in public_ops))
    for warning in warnings:
        print(f"WARN: {warning}")
    for error in errors:
        print(f"ERROR: {error}")
    if errors:
        print(f"FAILED with {len(errors)} error(s)")
        return 1
    print("OK: structure checks passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
