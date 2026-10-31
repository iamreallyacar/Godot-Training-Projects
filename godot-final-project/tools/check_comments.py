# Lists functions with no comment above them, and functions not separated by two blank lines
# Usage: python3 tools/check_comments.py   (from godot-final-project)
import sys,glob,re
for p in sorted(glob.glob('scripts/**/*.gd',recursive=True)+glob.glob('resources/*.gd')+glob.glob('tests/*.gd')):
    L=open(p).read().split('\n')
    for i,l in enumerate(L):
        # test names explain themselves
        if re.match(r'(static )?func ',l) and not l.startswith('func test_'):
            j=i-1
            while j>=0 and L[j].startswith('@'): j-=1
            if j<0 or not L[j].lstrip().startswith('#'):
                print(f'{p}:{i+1}: no comment: {l.strip()}')
        # two blank lines between functions
        if re.match(r'(static )?func ',l) and i>0:
            j=i-1
            k=j
            while j>=0 and (L[j].startswith('#') or L[j].startswith('@')): j-=1
            if any('# ===' in x for x in L[max(0,j-1):i]): continue
            if j>=2 and not (L[j]=='' and L[j-1]=='') and not L[j].startswith('class_name') and not L[j].startswith('extends'):
                print(f'{p}:{i+1}: spacing')
