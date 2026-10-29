#!/usr/bin/env python3
"""Print one row of an exported Elin data asset, with its hex arrays decoded.

Usage (from Elin-Research/):
    python3 tools/read_row.py SourceJob warrior
    python3 tools/read_row.py SourceJob warrior --pairs domain
    python3 tools/read_row.py SourceElement 101
    python3 tools/read_row.py SourceRace --list            list every row id

Unity stores int[] fields as hex: little-endian 32-bit integers. This script decodes a
hex field only when it finds `public int[] <field>;` in a Source*.cs file, and says where.
Fields it cannot type are printed raw.

`elements` is always decoded as (element id, value) pairs, as Element.GetElementMap does
(ELEMENT.cs). Use --pairs <field> to decode another field as pairs, but only after you have
read the code that parses that field. Each element id is looked up in SourceElement.asset.
"""

import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "Elin" / "src" / "Elin"
DATA = ROOT / "Elin" / "assets" / "ExportedProject" / "Assets" / "Resources" / "data" / "export"

HEX_FIELD = re.compile(r"^(    )([\w]+): ((?:[0-9a-f]{8})+)$")


def split_rows(asset_name):
    """Return the asset's rows as lists of raw lines."""
    path = DATA / f"{asset_name}.asset"
    if not path.is_file():
        sys.exit(f"ERROR: {path} not found")
    rows, current = [], None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("  - _index: "):
            current = [line]
            rows.append(current)
        elif current is not None and line.startswith("    "):
            current.append(line)
        elif current is not None:
            current = None
    return rows


def row_id(row):
    """Return the row's id value, or None if it has none."""
    for line in row:
        if line.startswith("    id: "):
            return line[len("    id: "):].strip().strip("'\"")
    return None


def field_type(field):
    """Return (type, file) for a Row field declared in a Source*.cs file, or (None, None)."""
    pattern = re.compile(rf"public (int|float|long)\[\] {re.escape(field)};")
    for path in sorted(SRC.glob("Source*.cs")) + [SRC / "CardRow.cs"]:
        if path.is_file():
            match = pattern.search(path.read_text(encoding="utf-8-sig"))
            if match:
                return match.group(1), path.name
    return None, None


def element_names():
    """Return a map from element id to 'alias (name)' from SourceElement.asset."""
    names = {}
    for row in split_rows("SourceElement"):
        fields = dict(l.strip().split(": ", 1) for l in row[1:] if ": " in l and l.startswith("    ") and not l.startswith("     "))
        if "id" in fields:
            names[int(fields["id"])] = f"{fields.get('alias', '?')} ({fields.get('name', '')})"
    return names


def decode(hex_text, kind):
    """Decode a Unity hex array into a list of numbers."""
    raw = bytes.fromhex(hex_text)
    if len(raw) % 4:
        sys.exit(f"ERROR: hex length {len(raw)} is not a multiple of 4")
    fmt = {"int": "<i", "float": "<f"}.get(kind)
    if fmt is None:
        sys.exit(f"ERROR: cannot decode type {kind}")
    return [struct.unpack(fmt, raw[n:n + 4])[0] for n in range(0, len(raw), 4)]


def main():
    """Find the requested row and print it with decoded fields."""
    args = sys.argv[1:]
    if len(args) < 2:
        print(__doc__)
        sys.exit(2)
    asset_name = args[0].removesuffix(".asset")
    rows = split_rows(asset_name)

    # List mode: print every row id and stop.
    if args[1] == "--list":
        for row in rows:
            print(row_id(row))
        return

    wanted = args[1]
    pair_fields = {"elements"}
    if "--pairs" in args:
        pair_fields.add(args[args.index("--pairs") + 1])
    matches = [r for r in rows if row_id(r) == wanted]
    if not matches:
        sys.exit(f"ERROR: no row with id '{wanted}' in {asset_name}.asset")
    if len(matches) > 1:
        print(f"WARNING: {len(matches)} rows have id '{wanted}'; printing all of them")
    names = None

    # Print each line, decoding typed hex fields below it.
    for row in matches:
        print(f"--- {asset_name}.asset, id: {wanted}")
        for line in row:
            print(line)
            match = HEX_FIELD.match(line)
            if not match:
                continue
            field, hex_text = match.group(2), match.group(3)
            kind, found_in = field_type(field)
            if kind is None:
                print(f"      (hex field '{field}': no int[]/float[] declaration found, left raw)")
                continue
            values = decode(hex_text, kind)
            print(f"      decoded as {kind}[] (declared in {found_in}): {values}")
            if field in pair_fields:
                if len(values) % 2:
                    print(f"      WARNING: odd number of values, cannot pair")
                    continue
                names = names or element_names()
                for n in range(0, len(values), 2):
                    label = names.get(values[n], "NOT IN SourceElement")
                    print(f"        element {values[n]} {label}: {values[n + 1]}")


if __name__ == "__main__":
    main()
