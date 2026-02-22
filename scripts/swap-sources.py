#!/usr/bin/env python3
"""
swap-sources.py - Convert Terraform module sources between local paths and HCP registry.

Usage:
    python3 scripts/swap-sources.py local     # registry -> relative paths (for development)
    python3 scripts/swap-sources.py registry  # relative -> registry paths (for publishing)

Scope: compositions/*/main.tf and blueprints/*/main.tf only.
Never touches examples/ or modules/.
"""

import sys
import re
import glob
import json
import os

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)
REGISTRY_ORG = "app.terraform.io/canani"
VERSION_CONSTRAINT = "~> 1.0"

# Load module map
with open(os.path.join(SCRIPT_DIR, "module-map.json")) as f:
    MODULE_MAP = json.load(f)

# Build reverse map: relative path -> registry name
NAME_TO_PATH = {name: entry["path"] for name, entry in MODULE_MAP.items()}
PATH_TO_NAME = {entry["path"]: name for name, entry in MODULE_MAP.items()}

# Target files
TARGET_FILES = sorted(
    glob.glob(os.path.join(REPO_ROOT, "compositions/*/main.tf"))
    + glob.glob(os.path.join(REPO_ROOT, "blueprints/*/main.tf"))
)


def to_local(lines):
    """Convert registry sources to relative paths, remove version lines."""
    result = []
    skip_version = False

    for line in lines:
        if skip_version:
            if re.match(r"\s+version\s*=\s*\"~>", line):
                skip_version = False
                continue  # remove the version line
            skip_version = False

        m = re.match(
            r'(\s+)source\s+=\s+"app\.terraform\.io/canani/([^/]+)/aws"', line
        )
        if m:
            indent = m.group(1)
            name = m.group(2)
            if name in NAME_TO_PATH:
                path = NAME_TO_PATH[name]
                result.append(f'{indent}source = "../../{path}"\n')
                skip_version = True
                continue

        result.append(line)

    return result


def to_registry(lines):
    """Convert relative paths to registry sources, add version lines."""
    result = []

    for line in lines:
        m = re.match(r'(\s+)source\s*=\s*"\.\./\.\./([^"]+)"', line)
        if m:
            indent = m.group(1)
            rel_path = m.group(2)
            if rel_path in PATH_TO_NAME:
                name = PATH_TO_NAME[rel_path]
                result.append(f'{indent}source  = "{REGISTRY_ORG}/{name}/aws"\n')
                result.append(f'{indent}version = "{VERSION_CONSTRAINT}"\n')
                continue

        result.append(line)

    return result


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("local", "registry"):
        print("Usage: python3 scripts/swap-sources.py [local|registry]")
        sys.exit(1)

    mode = sys.argv[1]
    convert = to_local if mode == "local" else to_registry
    changed = 0

    print(f"Mode: {mode}")
    print(f"Files: {len(TARGET_FILES)}")
    print()

    for filepath in TARGET_FILES:
        with open(filepath) as f:
            lines = f.readlines()

        new_lines = convert(lines)

        if lines != new_lines:
            with open(filepath, "w") as f:
                f.writelines(new_lines)
            rel = os.path.relpath(filepath, REPO_ROOT)
            print(f"  converted: {rel}")
            changed += 1

    print(f"\n{changed} files converted.")


if __name__ == "__main__":
    main()
