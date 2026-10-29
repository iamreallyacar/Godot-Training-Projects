#!/usr/bin/env python3
"""
Utility script to migrate and update requirement IDs across Documentation/ and godot-final-project/.
Performs single-pass regex replacement to ensure no double-replacements occur.
"""

import sys
import os
import re
import json
import glob

DOCS_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../Documentation"))
GODOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "../"))

def load_mapping(mapping_file):
    with open(mapping_file, "r", encoding="utf-8") as f:
        return json.load(f)

def get_target_files():
    files = []
    # Markdown documentation
    for root, _, filenames in os.walk(DOCS_DIR):
        for fn in filenames:
            if fn.endswith(".md"):
                files.append(os.path.join(root, fn))
    # Top-level MD files
    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../"))
    for top_md in ["CLAUDE.md", "README.md"]:
        p = os.path.join(repo_root, top_md)
        if os.path.isfile(p):
            files.append(p)
    # Godot GDScript and resources
    for root, _, filenames in os.walk(GODOT_DIR):
        # Exclude git, addons, reports
        if any(ignored in root for ignored in [".git", "addons", "reports"]):
            continue
        for fn in filenames:
            if fn.endswith((".gd", ".tres", ".tscn", ".md")):
                files.append(os.path.join(root, fn))
    return sorted(list(set(files)))

def apply_mapping(mapping, dry_run=True):
    # Sort keys by length descending to match longest first
    keys = sorted(mapping.keys(), key=lambda k: len(k), reverse=True)
    if not keys:
        print("Empty mapping. Nothing to do.")
        return

    pattern = re.compile(r'\b(' + '|'.join(re.escape(k) for k in keys) + r')\b')
    target_files = get_target_files()
    
    total_replacements = 0
    modified_files = 0
    replacement_counts = {k: 0 for k in mapping}

    for fpath in target_files:
        try:
            with open(fpath, "r", encoding="utf-8") as f:
                content = f.read()
        except Exception as e:
            print(f"Skipping {fpath}: {e}")
            continue

        def repl_func(match):
            nonlocal total_replacements
            matched = match.group(1)
            target = mapping[matched]
            replacement_counts[matched] += 1
            total_replacements += 1
            return target

        new_content, count = pattern.subn(repl_func, content)
        if count > 0:
            modified_files += 1
            rel_path = os.path.relpath(fpath, os.path.join(os.path.dirname(__file__), "../../"))
            print(f"{'[DRY RUN] ' if dry_run else ''}Updated {count} reference(s) in {rel_path}")
            if not dry_run:
                with open(fpath, "w", encoding="utf-8") as f:
                    f.write(new_content)

    print("-" * 60)
    print(f"Total replacements: {total_replacements} across {modified_files} files.")
    active_keys = {k: v for k, v in replacement_counts.items() if v > 0}
    print(f"Distinct IDs updated: {len(active_keys)}")

if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ["-h", "--help"]:
        print("Usage: migrate_requirements.py <mapping.json> [--write]")
        sys.exit(0)
    mapping_path = sys.argv[1]
    is_write = "--write" in sys.argv
    mapping = load_mapping(mapping_path)
    print(f"Loaded {len(mapping)} mappings from {mapping_path}")
    print(f"Mode: {'WRITE' if is_write else 'DRY RUN'}")
    apply_mapping(mapping, dry_run=not is_write)
