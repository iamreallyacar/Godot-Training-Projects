# Developer & Verification Tools

This directory contains standalone Python verification, code quality, and documentation audit utilities for the project.

---

## 1. Documentation & Requirements Tools

### `audit_requirements.py`
Tracks implementation against requirements by heading, using the `# Covers:` citations in tests and Slice Status in `Documentation/Agent Task List.md`. The rules are under Tracking in `Documentation/Architecture.md`. `run_tests.sh` runs it after the tests.

- **Checks performed**:
  - Requirement headings, citations and status rows all exist; finding none of them is a failure.
  - Every citation and status row names a real heading, and no heading repeats within a file.
  - A Done has a citing test and nothing missing, a Partial says what is missing, and a Not started has no citing test.
- **Usage**:
  ```bash
  python3 tools/audit_requirements.py             # problems and overall numbers
  python3 tools/audit_requirements.py --headings  # also every heading and its tests
  python3 tools/audit_requirements_test.py        # the audit's own tests
  ```
- **Exit code**: `0` when there are no problems, `1` otherwise.

### `attribute_usage.py`
Lists every requirement line that mentions an attribute (STR, END, DEX, PER, LER, WIL, CHA, MAG), grouped by file, so all places and formulas using an attribute can be seen at a glance. Read-only; it keeps no copy of the facts.

- **Usage**:
  ```bash
  python3 tools/attribute_usage.py          # all eight attributes
  python3 tools/attribute_usage.py dex per  # only the named ones
  ```
- **Exit code**: `0` on success, non-zero for an unknown attribute name.

---

## 2. Code Quality & Formatting Linters

### `check_comments.py`
Ensures that all GDScript functions have a preceding docstring/comment explaining their purpose and are separated by two blank lines as required by Code Style in `Documentation/Architecture.md`.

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
