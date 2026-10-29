# Elin Research

Notes on how Elin's gameplay systems work, read from the decompiled source in `Elin/`. Rules for writing them are in [AGENTS.md](AGENTS.md).

The older documents in `Unaudited/` were written without those rules and contain errors. Do not rely on them.

## Documents

| Document | Summary | Elin version | Verified by user |
| :--- | :--- | :--- | :--- |

## Glossary

Terms used across the documents. Add a term here before using it in a document.

| Term | Meaning | Code name |
| :--- | :--- | :--- |

## Tools

Run from `Elin-Research/`.

- `python3 tools/check_citations.py "<Document>.md" [--show]`: checks that code blocks match the source exactly and that every citation points to real lines or data rows. `--show` prints the cited lines.
- `python3 tools/read_row.py <Asset> <id> [--pairs <field>]`: prints one data row with its hex arrays decoded and element IDs named. `--list` lists row ids.
