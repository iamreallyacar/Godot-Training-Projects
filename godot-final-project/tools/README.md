# Developer & Verification Tools

This directory contains standalone Python verification, code quality, and documentation audit utilities for the project.

---

## 1. Documentation & Requirements Tools

### `audit_requirements.py`
Audits requirements documentation across `Documentation/Requirements/` and cross-references across `Documentation/` and `godot-final-project/`.

- **Checks performed**:
  - Sequential contiguity ($1..N$) across all 75 requirement prefixes with zero gaps or duplicate IDs.
  - Adherence to the **Dual Table Standard** (`| ID | Requirements | Priority |` with valid priority vocabulary).
  - Preservation of immutable `Turn Rules.md` (`TR-` IDs).
  - Validation of Entity Catalogs and matrix structures.
  - Zero dangling citations in markdown documentation and GDScript source files.
- **Usage**:
  ```bash
  python3 tools/audit_requirements.py
  ```
- **Exit code**: `0` on 100% pass, `1` if any errors detected.

### `attribute_usage.py`
Lists every requirement line that mentions an attribute (STR, END, DEX, PER, LER, WIL, CHA, MAG), grouped by file, so all places and formulas using an attribute can be seen at a glance. Read-only; it keeps no copy of the facts.

- **Usage**:
  ```bash
  python3 tools/attribute_usage.py          # all six attributes
  python3 tools/attribute_usage.py dex per  # only the named ones
  ```
- **Exit code**: `0` on success, non-zero for an unknown attribute name.

### `migrate_requirements.py`
Performs atomic, single-pass regex replacement of requirement IDs across markdown documentation, GDScript code, and tests using an input JSON mapping file.

- **Usage**:
  ```bash
  # Dry run (inspect proposed changes without writing)
  python3 tools/migrate_requirements.py mapping.json

  # Apply replacements across repository
  python3 tools/migrate_requirements.py mapping.json --write
  ```

---

## 2. Code Quality & Formatting Linters

### `check_comments.py`
Ensures that all GDScript functions have a preceding docstring/comment explaining their purpose and are separated by two blank lines as required by project conventions in `CLAUDE.md`.

- **Usage**:
  ```bash
  python3 tools/check_comments.py
  ```

### `check_blocks.py`
Lists code blocks inside functions that follow a blank line but lack a preceding block explanation comment.

- **Usage**:
  ```bash
  python3 tools/check_blocks.py
  ```

### `check_warnings.py`
Connects to Godot Language Server Protocol (port 6005) when the Godot editor is running to inspect GDScript compiler warnings and static analysis errors.

- **Usage**:
  ```bash
  python3 tools/check_warnings.py .
  ```
