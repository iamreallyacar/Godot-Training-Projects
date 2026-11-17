# Tracks implementation against requirements by heading (see Tracking in TESTING.md)
# Fails if a citation, status row or [[Requirements/...]] link is wrong, or if there is nothing to check. Exit code 0
# means no problems
# Usage: python3 tools/audit_requirements.py [--headings] [--open]   (--headings lists every heading and its tests, --open lists every line tagged [?], [Conflict] or [Provisional])
import glob, os, re, sys

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
GODOT_DIR = os.path.dirname(TOOLS_DIR)
REPOSITORY_DIR = os.path.dirname(GODOT_DIR)
REQUIREMENTS_DIR = os.path.join(REPOSITORY_DIR, 'Requirements')
TASK_LIST = os.path.join(REPOSITORY_DIR, 'TASKS.md')
# Files in the requirements folder that list or collect things and hold no requirements; their links are still checked
INDEX_FILES = {'README.md', 'BACKLOG.md'}

STATUS_SECTION = '## Slice Status'
STATUSES = ['Done', 'Partial', 'Not started']
ROW_CELLS = 4
OPEN_TAGS = ['[?]', '[Conflict]', '[Provisional]']
LINK = re.compile(r'^\[\[(.+#.+)\]\]$')
CITATION = re.compile(r'^\s*#\s*Covers:\s*(.+?)\s*$', re.M)
CODE_SPAN = re.compile(r'`[^`\n]*`')
REQUIREMENT_LINK = re.compile(r'\[\[(Requirements/[^\]#]+)(?:#([^\]]+))?\]\]')
# The folders under the Godot project that hold no files of ours
SKIPPED_FOLDERS = {'addons', '.godot'}


# Returns every heading in a Markdown text, without its hashes
def parse_headings(text):
    headings = []
    in_fence = False
    for line in text.split('\n'):
        if line.startswith('```'):
            in_fence = not in_fence
        elif not in_fence and re.match(r'#{1,6} ', line):
            headings.append(line.lstrip('#').strip())
    return headings


# Returns each tagged line of a Markdown text with the heading it is under
def parse_open_items(text):
    items = []
    heading = ''
    in_fence = False
    for line in text.split('\n'):
        if line.startswith('```'):
            in_fence = not in_fence
        elif not in_fence and re.match(r'#{1,6} ', line):
            heading = line.lstrip('#').strip()
        elif not in_fence and any(tag in line for tag in OPEN_TAGS):
            items.append({'heading': heading, 'line': line.strip()})
    return items


# Returns every [[Requirements/File#Heading]] or [[Requirements/File]] link in a text, as (file, heading);
# the heading is empty for a link to a whole file. A link inside a code span is an example, not a link
def parse_links(text):
    return [(name, heading) for name, heading in REQUIREMENT_LINK.findall(CODE_SPAN.sub('', text))]


# Returns every requirement heading a test file cites
def parse_citations(text):
    return CITATION.findall(text)


# Returns the rows of the status table in the task list; a table that cannot be read raises ValueError
def parse_status_rows(text):
    lines = text.split('\n')
    if STATUS_SECTION not in lines:
        raise ValueError(f'no "{STATUS_SECTION}" section in the task list')

    # The table ends at the next section; its first two lines are the header
    section = []
    for line in lines[lines.index(STATUS_SECTION) + 1:]:
        if line.startswith('## '):
            break
        section.append(line)
    table = [line for line in section if line.startswith('|')][2:]
    if not table:
        raise ValueError(f'the "{STATUS_SECTION}" table has no rows')
    return [parse_status_row(line) for line in table]


# Returns one table line as a row
def parse_status_row(line):
    cells = [cell.strip() for cell in line.strip().strip('|').split('|')]
    if len(cells) != ROW_CELLS:
        raise ValueError(f'expected {ROW_CELLS} cells: {line}')
    link = LINK.match(cells[1])
    if not link:
        raise ValueError(f'expected a [[File#Heading]] link: {line}')
    return {'item': cells[0], 'target': link.group(1), 'status': cells[2], 'missing': cells[3]}


# Returns a problem for each heading a citation could not tell apart
def check_headings(headings):
    if not headings:
        return ['found no requirement headings']
    problems = []
    for name, found in headings.items():
        for heading in sorted({h for h in found if found.count(h) > 1}):
            problems.append(f'{name}: heading "{heading}" appears twice, so a citation of it is ambiguous')
    return problems


# Returns a problem for each citation of a heading that does not exist
def check_citations(targets, citations):
    if not citations:
        return ['found no Covers citations in the tests']
    return [f'{", ".join(files)}: cites missing heading {target}' for target, files in citations.items() if target not in targets]


# Returns a problem for each status that its row or the tests contradict
def check_row(row, targets, citations):
    target, status, missing = row['target'], row['status'], row['missing']
    if target not in targets:
        return [f'status row for missing heading {target}']
    if status not in STATUSES:
        return [f'{target}: unknown status "{status}", expected one of {", ".join(STATUSES)}']
    if status == 'Done' and target not in citations:
        return [f'{target}: Done needs a test that cites it']
    if status == 'Done' and missing:
        return [f'{target}: Done cannot list something missing: {missing}']
    if status == 'Partial' and not missing:
        return [f'{target}: Partial must say what is missing']
    if status == 'Not started' and target in citations:
        return [f'{target}: Not started, but {", ".join(citations[target])} cites it']
    return []


# Returns a problem for each link to a requirement file or heading that does not exist; links maps a path to
# what it links to
def check_links(headings, links):
    problems = []
    for path, found in links.items():
        for name, heading in found:
            if name not in headings:
                problems.append(f'{path}: links to missing file {name}')
            elif heading and heading not in headings[name]:
                problems.append(f'{path}: links to missing heading {name}#{heading}')
    return problems


# Returns every problem found; headings maps a file to its headings, citations maps a heading to its test files
def check(headings, citations, rows):
    targets = {f'{name}#{heading}' for name, found in headings.items() for heading in found}
    problems = check_headings(headings) + check_citations(targets, citations)

    # Each heading has one status
    seen = set()
    for row in rows:
        if row['target'] in seen:
            problems.append(f'{row["target"]}: more than one status row')
        seen.add(row['target'])
        problems += check_row(row, targets, citations)
    return problems


# Returns a file's whole text
def read_text(path):
    with open(path, encoding='utf-8') as file:
        return file.read()


# Returns every requirement file in a folder, in name order; the index files hold no requirements
def requirement_paths(folder):
    return [path for path in sorted(glob.glob(os.path.join(folder, '*.md'))) if os.path.basename(path) not in INDEX_FILES]


# Returns the headings of every requirement file
def read_headings():
    paths = requirement_paths(REQUIREMENTS_DIR)
    return {'Requirements/' + os.path.basename(path)[:-3]: parse_headings(read_text(path)) for path in paths}


# Returns the citations of every test, and the test files that have none
def read_citations():
    citations = {}
    uncited = []
    for path in sorted(glob.glob(os.path.join(GODOT_DIR, 'tests', '**', '*_test.gd'), recursive=True)):
        name = os.path.relpath(path, GODOT_DIR)
        found = parse_citations(read_text(path))
        if not found:
            uncited.append(name)
        for target in found:
            citations.setdefault(target, []).append(name)
    return citations, uncited


# Returns the requirement links in every Markdown file and GDScript file of ours, by path. The task list is
# left out, as its status rows are checked on their own
def read_links():
    paths = glob.glob(os.path.join(REPOSITORY_DIR, '*.md')) + glob.glob(os.path.join(REQUIREMENTS_DIR, '*.md'))
    for pattern in ('*.gd', '*.md'):
        for path in glob.glob(os.path.join(GODOT_DIR, '**', pattern), recursive=True):
            if not SKIPPED_FOLDERS & set(os.path.relpath(path, GODOT_DIR).split(os.sep)):
                paths.append(path)
    links = {}
    for path in sorted(paths):
        if os.path.samefile(path, TASK_LIST):
            continue
        found = parse_links(read_text(path))
        if found:
            links[os.path.relpath(path, REPOSITORY_DIR)] = found
    return links


# Prints every heading and the tests that cite it
def print_headings(headings, citations):
    for name, found in headings.items():
        print(f'-- {name}')
        for heading in found:
            files = citations.get(f'{name}#{heading}', [])
            print(f'   [{"x" if files else " "}] {heading}  {", ".join(files)}')


# Prints every open item in the requirements, by file
def print_open_items():
    paths = requirement_paths(REQUIREMENTS_DIR)
    counts = dict.fromkeys(OPEN_TAGS, 0)
    for path in paths:
        items = parse_open_items(read_text(path))
        if items:
            print(f'-- {os.path.basename(path)[:-3]}')
        for item in items:
            print(f'   {item["heading"]}: {item["line"]}')
            for tag in OPEN_TAGS:
                counts[tag] += tag in item['line']
    print('Open items: ' + ' | '.join(f'{count} lines with {tag}' for tag, count in counts.items()))


# Prints the overall numbers
def print_summary(headings, citations, uncited, rows):
    total = sum(len(found) for found in headings.values())
    print(f'Requirement headings: {total} | cited by tests: {len(citations)}')
    print('Slice Status: ' + ' | '.join(f'{sum(row["status"] == s for row in rows)} {s}' for s in STATUSES))
    if uncited:
        print(f'Test files with no citation: {", ".join(uncited)}')


# Runs the audit and exits with 1 on any problem
def main():
    headings = read_headings()
    citations, uncited = read_citations()
    try:
        rows = parse_status_rows(read_text(TASK_LIST))
    except ValueError as error:
        sys.exit(f'AUDIT FAILED: {error}')

    if '--headings' in sys.argv:
        print_headings(headings, citations)
    if '--open' in sys.argv:
        print_open_items()
    print_summary(headings, citations, uncited, rows)
    problems = check(headings, citations, rows) + check_links(headings, read_links())
    if problems:
        print('\n'.join(f'  {problem}' for problem in problems))
        sys.exit(f'AUDIT FAILED: {len(problems)} problem(s)')
    print('AUDIT PASSED')


if __name__ == '__main__':
    main()
