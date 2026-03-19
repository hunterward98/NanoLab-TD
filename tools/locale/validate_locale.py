#!/usr/bin/env python3
"""Validate localization: check tr() keys match PO entries and vice versa."""

import os
import re
import sys

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LOCALE_DIR = os.path.join(PROJECT_ROOT, "assets", "locale")
SKIP_DIRS = {"_reference", "tower-defense", ".godot", ".git", "tools"}


def parse_po_keys(po_path: str) -> set[str]:
    """Extract all msgid keys from a PO file."""
    keys = set()
    with open(po_path, "r", encoding="utf-8") as f:
        for line in f:
            m = re.match(r'^msgid "(.+)"$', line.strip())
            if m:
                keys.add(m.group(1))
    return keys


def find_tr_keys(root: str) -> set[str]:
    """Find all tr("KEY") calls in GDScript files."""
    keys = set()
    pattern = re.compile(r'tr\("([A-Z][A-Z0-9_]+)"\)')
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fn in filenames:
            if fn.endswith(".gd"):
                fpath = os.path.join(dirpath, fn)
                with open(fpath, "r", encoding="utf-8") as f:
                    for line_num, line in enumerate(f, 1):
                        for m in pattern.finditer(line):
                            keys.add(m.group(1))
    return keys


def main() -> int:
    en_po = os.path.join(LOCALE_DIR, "en.po")
    es_po = os.path.join(LOCALE_DIR, "es.po")

    if not os.path.exists(en_po):
        print(f"ERROR: {en_po} not found")
        return 1
    if not os.path.exists(es_po):
        print(f"ERROR: {es_po} not found")
        return 1

    en_keys = parse_po_keys(en_po)
    es_keys = parse_po_keys(es_po)
    code_keys = find_tr_keys(PROJECT_ROOT)

    errors = 0

    # Keys in code but missing from en.po
    missing_en = code_keys - en_keys
    if missing_en:
        print("Keys used in code but missing from en.po:")
        for k in sorted(missing_en):
            print(f"  - {k}")
        errors += len(missing_en)

    # Keys in code but missing from es.po
    missing_es = code_keys - es_keys
    if missing_es:
        print("Keys used in code but missing from es.po:")
        for k in sorted(missing_es):
            print(f"  - {k}")
        errors += len(missing_es)

    # Keys in en.po but not used in code (orphaned)
    orphaned = en_keys - code_keys
    if orphaned:
        print("Keys in en.po but not used in code (orphaned):")
        for k in sorted(orphaned):
            print(f"  - {k}")

    # Keys in en.po but missing from es.po
    en_only = en_keys - es_keys
    if en_only:
        print("Keys in en.po but missing from es.po:")
        for k in sorted(en_only):
            print(f"  - {k}")
        errors += len(en_only)

    if errors == 0:
        print(f"OK: {len(code_keys)} keys in code, {len(en_keys)} in en.po, {len(es_keys)} in es.po")
    else:
        print(f"\n{errors} error(s) found")

    return 1 if errors > 0 else 0


if __name__ == "__main__":
    sys.exit(main())
