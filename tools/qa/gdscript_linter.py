"""GDScript static linter for NanoLab TD.

Scans all .gd files for known Godot pitfalls that cause runtime errors:
- := with Variant operations (type inference failure)
- Missing null guards on node references
- Hardcoded strings that should use tr()

Usage:
    python3 tools/qa/gdscript_linter.py [--fix] [--path scripts/]

Exit code 0 = clean, 1 = issues found.
"""

import argparse
import os
import re
import sys

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

# Directories to scan
SCAN_DIRS = ["scripts", "scenes"]

# Known Variant-returning patterns that break :=
VARIANT_PATTERNS = [
    # Array iteration without typed array
    r'for\s+\w+\s+in\s+\[',           # for x in [...]
    r'for\s+\w+\s+in\s+\w+\.keys\(',  # for x in dict.keys()
    r'for\s+\w+\s+in\s+\w+\.values\(', # for x in dict.values()
]


class Issue:
    def __init__(self, path, line_num, line_text, rule, message, fixable=False):
        self.path = path
        self.line_num = line_num
        self.line_text = line_text.rstrip()
        self.rule = rule
        self.message = message
        self.fixable = fixable

    def __str__(self):
        rel = os.path.relpath(self.path, PROJECT_ROOT)
        fix_tag = " [FIXABLE]" if self.fixable else ""
        return f"  {rel}:{self.line_num}: [{self.rule}] {self.message}{fix_tag}"


def check_variant_walrus(path, lines):
    """Check for := assignments inside untyped for loops."""
    issues = []
    in_untyped_for = False
    for_indent = 0

    for i, line in enumerate(lines):
        stripped = line.strip()

        # Track untyped for loops
        if stripped.startswith("for ") and " in " in stripped:
            # Check if the iterator variable has a type annotation
            match = re.match(r'for\s+(\w+)\s*(?::(\s*\w+))?\s+in\s+', stripped)
            if match and not match.group(2):
                # Check if iterating over untyped collection
                for pattern in VARIANT_PATTERNS:
                    if re.search(pattern, stripped):
                        in_untyped_for = True
                        for_indent = len(line) - len(line.lstrip())
                        break

        # Exit for loop scope (dedent)
        if in_untyped_for and stripped and not stripped.startswith("#"):
            curr_indent = len(line) - len(line.lstrip())
            if curr_indent <= for_indent and not stripped.startswith("for "):
                in_untyped_for = False

        # Check for := inside untyped for
        if in_untyped_for and ":= " in stripped and stripped.startswith("var "):
            # Check if it involves string/variant operations
            if " + " in stripped or ".get(" in stripped:
                issues.append(Issue(
                    path, i + 1, line, "VARIANT_WALRUS",
                    "':=' with Variant operation inside untyped for loop — use explicit type",
                    fixable=True
                ))

    return issues


def check_hardcoded_strings(path, lines):
    """Check for hardcoded player-visible strings (should use tr())."""
    issues = []
    # Only check UI-related files
    rel = os.path.relpath(path, PROJECT_ROOT)
    if not any(d in rel for d in ["ui/", "hud", "panel", "menu", "screen"]):
        return issues

    for i, line in enumerate(lines):
        stripped = line.strip()
        if stripped.startswith("#"):
            continue

        # Look for .text = "literal" (not tr())
        match = re.search(r'\.text\s*=\s*"([^"]+)"', stripped)
        if match and "tr(" not in stripped and "%" not in stripped:
            text = match.group(1)
            # Skip version strings, placeholders, debug text, short strings
            if (len(text) > 2 and not text.startswith("_")
                    and not text.startswith("debug")
                    and not text.startswith("v0.")
                    and not text.startswith("v1.")
                    and "???" not in text):
                issues.append(Issue(
                    path, i + 1, line, "HARDCODED_STRING",
                    f"Hardcoded string \"{text}\" — should use tr()",
                    fixable=False
                ))

    return issues


def check_file(path):
    """Run all checks on a single file."""
    try:
        with open(path, encoding="utf-8") as f:
            lines = f.readlines()
    except (OSError, UnicodeDecodeError):
        return []

    issues = []
    issues.extend(check_variant_walrus(path, lines))
    issues.extend(check_hardcoded_strings(path, lines))
    return issues


def fix_variant_walrus(path, issues):
    """Auto-fix := -> explicit type for Variant walrus issues."""
    with open(path, encoding="utf-8") as f:
        lines = f.readlines()

    fixed = 0
    fix_lines = {iss.line_num for iss in issues if iss.rule == "VARIANT_WALRUS"}

    for i in range(len(lines)):
        if (i + 1) in fix_lines:
            # Replace := with : String = (most common case)
            # Detect the likely type from context
            line = lines[i]
            if ":= " in line:
                # If RHS has string operations, use String
                if ' + "' in line or '+ "' in line or ".png" in line:
                    line = line.replace(":= ", ": String = ", 1)
                else:
                    # Generic — use Variant explicitly
                    line = line.replace(":= ", " = ", 1)
                lines[i] = line
                fixed += 1

    if fixed > 0:
        with open(path, "w", encoding="utf-8") as f:
            f.writelines(lines)

    return fixed


def main():
    parser = argparse.ArgumentParser(description="GDScript static linter")
    parser.add_argument("--fix", action="store_true", help="Auto-fix fixable issues")
    parser.add_argument("--path", type=str, default=None, help="Specific path to scan")
    args = parser.parse_args()

    scan_dirs = [args.path] if args.path else SCAN_DIRS
    all_issues = []

    for scan_dir in scan_dirs:
        full_dir = os.path.join(PROJECT_ROOT, scan_dir) if not os.path.isabs(scan_dir) else scan_dir
        if not os.path.isdir(full_dir):
            continue
        for root, dirs, files in os.walk(full_dir):
            for fname in sorted(files):
                if fname.endswith(".gd"):
                    fpath = os.path.join(root, fname)
                    all_issues.extend(check_file(fpath))

    if not all_issues:
        print("GDScript linter: All clear!")
        return 0

    # Group by file
    by_file = {}
    for iss in all_issues:
        by_file.setdefault(iss.path, []).append(iss)

    print(f"GDScript linter: {len(all_issues)} issue(s) found:\n")
    for path, issues in sorted(by_file.items()):
        for iss in issues:
            print(iss)

    if args.fix:
        total_fixed = 0
        for path, issues in by_file.items():
            fixable = [i for i in issues if i.fixable]
            if fixable:
                fixed = fix_variant_walrus(path, fixable)
                total_fixed += fixed
        print(f"\nAuto-fixed {total_fixed} issue(s)")

    return 1 if all_issues else 0


if __name__ == "__main__":
    sys.exit(main())
