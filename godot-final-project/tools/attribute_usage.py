# Lists every line in the requirements that mentions an attribute, grouped by attribute and file
# Usage: python3 tools/attribute_usage.py [STR END DEX PER LER WIL CHA MAG]   (no arguments lists all eight)
import sys, re, glob, os

ATTRIBUTES = ['STR', 'END', 'DEX', 'PER', 'LER', 'WIL', 'CHA', 'MAG']
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Documentation')


# Prints every requirement line that mentions the attribute as a whole word
def report(attribute):
    pattern = re.compile(r'\b' + attribute + r'\b')
    print(f'===== {attribute} =====')
    for path in sorted(glob.glob(os.path.join(ROOT, 'Requirements', '*.md'))):
        hits = [(n, line.strip()) for n, line in enumerate(open(path, encoding='utf-8'), 1) if pattern.search(line)]
        if not hits:
            continue
        print(f'-- {os.path.basename(path)}')
        for n, line in hits:
            print(f'   {n}: {line[:160]}')
    print()


wanted = [a.upper() for a in sys.argv[1:]] or ATTRIBUTES
for a in wanted:
    if a not in ATTRIBUTES:
        sys.exit(f'Unknown attribute {a}; expected one of {", ".join(ATTRIBUTES)}')
    report(a)
