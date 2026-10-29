#!/usr/bin/env python3
"""Check the citations in Elin-Research documents against the Elin source.

Usage (from Elin-Research/):
    python3 tools/check_citations.py "Luck.md"           check one document
    python3 tools/check_citations.py "Luck.md" --show    also print every cited source line
    python3 tools/check_citations.py --all               check every document outside Unaudited/

What it checks:
    1. Every ```csharp block has a `Source: ` line directly above it, in the form
       Source: `Dice.cs:59-79`
       and the block matches those source lines exactly (indentation is normalised,
       nothing else is). Elisions, added comments and renamed variables all fail.
    2. Every code citation (`File.cs:N` or `File.cs:N-M`, path relative to Elin/src/Elin/)
       names a file that exists and lines that exist.
    3. Every data citation (`SourceX.asset, id: foo`) names a row that exists.

It cannot check that prose says what the cited lines say. Use --show and read them.
Exit code is 1 if anything fails.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "Elin" / "src" / "Elin"
DATA = ROOT / "Elin" / "assets" / "ExportedProject" / "Assets" / "Resources" / "data" / "export"

CODE_CITE = re.compile(r"(?<![\w/.])((?:[\w.\-]+/)*[\w\-]+\.cs):(\d+)(?:-(\d+))?")
DATA_CITE = re.compile(r"(Source\w+\.asset), id: ([^\s`,;)|]+)")
SOURCE_LINE = re.compile(r"^Source: `((?:[\w.\-]+/)*[\w\-]+\.cs):(\d+)(?:-(\d+))?`\s*$")
FENCE = re.compile(r"^(\s*)(```+|~~~+)\s*(\S*)")

_file_cache = {}
_row_cache = {}


def read_source(rel_path):
    """Return the lines of a source file, or None if it does not exist."""
    if rel_path not in _file_cache:
        path = SRC / rel_path
        _file_cache[rel_path] = path.read_text(encoding="utf-8-sig").splitlines() if path.is_file() else None
    return _file_cache[rel_path]


def asset_ids(asset):
    """Return the set of row ids in a data asset, or None if it does not exist."""
    if asset not in _row_cache:
        path = DATA / asset
        if not path.is_file():
            _row_cache[asset] = None
        else:
            ids = set()
            for line in path.read_text(encoding="utf-8").splitlines():
                if line.startswith("    id: "):
                    ids.add(line[len("    id: "):].strip().strip("'\""))
            _row_cache[asset] = ids
    return _row_cache[asset]


def normalise(lines):
    """Expand tabs, strip trailing spaces, and remove the common indentation."""
    lines = [l.expandtabs(4).rstrip() for l in lines]
    while lines and not lines[0]:
        lines.pop(0)
    while lines and not lines[-1]:
        lines.pop()
    indents = [len(l) - len(l.lstrip()) for l in lines if l]
    cut = min(indents) if indents else 0
    return [l[cut:] for l in lines]


def check_range(rel_path, start, end):
    """Return an error message if the cited file or lines do not exist, else None."""
    lines = read_source(rel_path)
    if lines is None:
        return f"file not found: Elin/src/Elin/{rel_path}"
    if start < 1 or end < start or end > len(lines):
        return f"lines {start}-{end} out of range ({rel_path} has {len(lines)} lines)"
    return None


def check_document(doc, show):
    """Check one document and return the number of failures."""
    failures = 0
    text = doc.read_text(encoding="utf-8").splitlines()
    in_block = False
    block_lang = ""
    block_source = None
    block_start = 0
    block_lines = []

    def fail(line_no, message):
        nonlocal failures
        failures += 1
        print(f"FAIL {doc.name}:{line_no}: {message}")

    for i, line in enumerate(text, start=1):
        fence = FENCE.match(line)

        # Collect code block contents and compare csharp blocks when they close.
        if in_block:
            if fence and not fence.group(3):
                in_block = False
                if block_lang in ("csharp", "cs", "c#"):
                    if block_source is None:
                        fail(block_start, "csharp block has no `Source: ` line directly above it")
                    else:
                        rel, start, end = block_source
                        error = check_range(rel, start, end)
                        if error:
                            fail(block_start, error)
                        elif normalise(block_lines) != normalise(read_source(rel)[start - 1:end]):
                            fail(block_start, f"block does not match {rel}:{start}-{end} exactly")
                            print(f"    first difference:")
                            ours, theirs = normalise(block_lines), normalise(read_source(rel)[start - 1:end])
                            for n in range(max(len(ours), len(theirs))):
                                a = ours[n] if n < len(ours) else "<missing>"
                                b = theirs[n] if n < len(theirs) else "<missing>"
                                if a != b:
                                    print(f"      document: {a}\n      source:   {b}")
                                    break
                continue
            block_lines.append(line)
            continue

        if fence:
            in_block = True
            block_lang = fence.group(3).lower()
            block_start = i
            block_lines = []
            prev = text[i - 2] if i >= 2 else ""
            match = SOURCE_LINE.match(prev.strip())
            if match:
                block_source = (match.group(1), int(match.group(2)), int(match.group(3) or match.group(2)))
            else:
                block_source = None
            continue

        # Check inline code citations outside code blocks.
        for match in CODE_CITE.finditer(line):
            rel, start = match.group(1), int(match.group(2))
            end = int(match.group(3) or start)
            error = check_range(rel, start, end)
            if error:
                fail(i, f"{match.group(0)}: {error}")
            elif show:
                print(f"{doc.name}:{i} cites {match.group(0)}")
                for n in range(start, min(end, start + 39) + 1):
                    print(f"    {n:>6}: {read_source(rel)[n - 1].rstrip()}")
                if end > start + 39:
                    print(f"    ... ({end - start - 39} more lines)")

        # Check inline data citations outside code blocks.
        for match in DATA_CITE.finditer(line):
            asset, row_id = match.group(1), match.group(2)
            ids = asset_ids(asset)
            if ids is None:
                fail(i, f"{asset}: asset not found")
            elif row_id not in ids:
                fail(i, f"{asset}, id: {row_id}: row not found")

    if in_block:
        fail(block_start, "code block is never closed")
    return failures


def main():
    """Parse arguments, check the documents and print a summary."""
    args = sys.argv[1:]
    show = "--show" in args
    names = [a for a in args if not a.startswith("--")]
    if "--all" in args:
        docs = sorted(p for p in ROOT.glob("*.md") if p.name not in ("AGENTS.md", "README.md", "CLAUDE.md"))
    elif names:
        docs = [ROOT / n if not Path(n).is_absolute() else Path(n) for n in names]
    else:
        print(__doc__)
        sys.exit(2)

    total = 0
    for doc in docs:
        if not doc.is_file():
            print(f"FAIL {doc}: document not found")
            total += 1
            continue
        total += check_document(doc, show)
    print(f"\n{len(docs)} document(s) checked, {total} failure(s).")
    sys.exit(1 if total else 0)


if __name__ == "__main__":
    main()
