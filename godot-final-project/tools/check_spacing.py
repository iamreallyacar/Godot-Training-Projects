# Lists functions not separated from the code before them by two blank lines
# Usage: python3 tools/check_spacing.py   (from godot-final-project)
import glob
import re

for path in sorted(glob.glob('scripts/**/*.gd', recursive=True) + glob.glob('tests/*.gd')):
    lines = open(path).read().split('\n')
    for number, line in enumerate(lines):
        if not re.match(r'(static )?func ', line) or number == 0:
            continue
        above = number - 1
        while above >= 0 and lines[above].startswith(('#', '@')):
            above -= 1
        if above < 2 or lines[above].startswith(('class_name', 'extends')):
            continue
        if lines[above] != '' or lines[above - 1] != '':
            print(f'{path}:{number + 1}: {line.strip()}')
