# Lists blocks of code inside functions that follow a blank line but don't start with a comment
# Usage: python3 tools/check_blocks.py   (from godot-final-project)
import glob,re
for p in sorted(glob.glob('scripts/**/*.gd',recursive=True)+glob.glob('resources/*.gd')+glob.glob('tests/*.gd')):
    L=open(p).read().split('\n'); infunc=False
    for i,l in enumerate(L):
        if re.match(r'(static )?func ',l): infunc=True; continue
        if l and not l[0].isspace(): infunc=False
        if infunc and i>0 and L[i-1].strip()=='' and l.strip() and not l.strip().startswith('#'):
            # skip if the previous non-blank line is the end of the function (next func ahead) handled by indentation
            print(f'{p}:{i+1}: {l.strip()[:90]}')
