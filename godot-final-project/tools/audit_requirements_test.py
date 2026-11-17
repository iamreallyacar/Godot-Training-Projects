# Checks the rules of audit_requirements.py on small made-up inputs
# Usage: python3 tools/audit_requirements_test.py
import os, sys, tempfile, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audit_requirements as audit

HEADINGS = {'Requirements/Arithmetic': ['Arithmetic', 'curve', 'rnd']}
CURVE = 'Requirements/Arithmetic#curve'
RND = 'Requirements/Arithmetic#rnd'
TEST_FILE = 'tests/arithmetic_test.gd'


# Makes one row of the status table
def row(target, status, missing=''):
    return {'item': 'Attacks', 'target': target, 'status': status, 'missing': missing}


class RequirementPaths(unittest.TestCase):
    def test_leaves_out_the_index_file(self):
        with tempfile.TemporaryDirectory() as folder:
            for name in ('Arithmetic.md', 'README.md', 'Combat.md'):
                open(os.path.join(folder, name), 'w').close()
            names = [os.path.basename(path) for path in audit.requirement_paths(folder)]
        self.assertEqual(names, ['Arithmetic.md', 'Combat.md'])

    def test_leaves_out_the_backlog(self):
        with tempfile.TemporaryDirectory() as folder:
            for name in ('Arithmetic.md', 'BACKLOG.md', 'README.md'):
                open(os.path.join(folder, name), 'w').close()
            names = [os.path.basename(path) for path in audit.requirement_paths(folder)]
        self.assertEqual(names, ['Arithmetic.md'])


class ParseHeadings(unittest.TestCase):
    def test_finds_every_level(self):
        self.assertEqual(audit.parse_headings('# One\ntext\n## Two\n### Three\n'), ['One', 'Two', 'Three'])

    def test_ignores_comments_inside_code_fences(self):
        self.assertEqual(audit.parse_headings('# One\n```\n# not a heading\n```\n'), ['One'])


class ParseLinks(unittest.TestCase):
    def test_finds_links_to_headings_and_to_files(self):
        text = '# Shows HP (see [[Requirements/Turn Rules#Next Turn]] and [[Requirements/Arithmetic]])\n'
        self.assertEqual(audit.parse_links(text), [('Requirements/Turn Rules', 'Next Turn'), ('Requirements/Arithmetic', '')])

    def test_ignores_examples_in_code_spans(self):
        self.assertEqual(audit.parse_links('written as `[[Requirements/File#Heading]]`\n'), [])

    def test_ignores_links_outside_requirements(self):
        self.assertEqual(audit.parse_links('see [[README#Open Items]]\n'), [])


class CheckLinks(unittest.TestCase):
    def test_links_that_exist_pass(self):
        links = {'ARCHITECTURE.md': [('Requirements/Arithmetic', 'curve'), ('Requirements/Arithmetic', '')]}
        self.assertEqual(audit.check_links(HEADINGS, links), [])

    def test_link_to_a_missing_heading_fails(self):
        self.assertTrue(audit.check_links(HEADINGS, {'scripts/hud.gd': [('Requirements/Arithmetic', 'gone')]}))

    def test_link_to_a_missing_file_fails(self):
        self.assertTrue(audit.check_links(HEADINGS, {'scripts/hud.gd': [('Requirements/Gone', '')]}))


class ParseCitations(unittest.TestCase):
    def test_finds_citations_with_spaces(self):
        text = 'extends GdUnitTestSuite\n# Covers: Requirements/Turn Rules#Next Turn\n# Covers: ' + CURVE + '\n'
        self.assertEqual(audit.parse_citations(text), ['Requirements/Turn Rules#Next Turn', CURVE])

    def test_ignores_other_comments(self):
        self.assertEqual(audit.parse_citations('# Checks Requirements/Arithmetic.md\n'), [])


class ParseStatusRows(unittest.TestCase):
    def table(self, *rows):
        header = ['# Task List', '', '## Slice Status', '', '| Slice item | Requirement | Status | Missing |', '| :--- | :--- | :--- | :--- |']
        return '\n'.join(header + list(rows) + ['', '## Backlog', '', '| not | part | of | it |'])

    def test_reads_rows_and_stops_at_the_next_section(self):
        rows = audit.parse_status_rows(self.table('| Attacks | [[' + CURVE + ']] | Partial | Not in play |'))
        self.assertEqual(rows, [row(CURVE, 'Partial', 'Not in play')])

    def test_empty_cell_is_an_empty_string(self):
        rows = audit.parse_status_rows(self.table('| Attacks | [[' + CURVE + ']] | Not started | |'))
        self.assertEqual(rows[0]['missing'], '')

    def test_missing_section_fails(self):
        with self.assertRaises(ValueError):
            audit.parse_status_rows('# Task List\n')

    def test_empty_table_fails(self):
        with self.assertRaises(ValueError):
            audit.parse_status_rows(self.table())

    def test_row_without_a_link_fails(self):
        with self.assertRaises(ValueError):
            audit.parse_status_rows(self.table('| Attacks | curve | Partial | Not in play |'))


class ParseOpenItems(unittest.TestCase):
    def test_finds_each_tag_under_its_heading(self):
        text = '# One\n- Sleeping starts by [?]\n## Two\n- [Provisional] A rule\n- [Conflict] A or B?\n'
        self.assertEqual(audit.parse_open_items(text), [
            {'heading': 'One', 'line': '- Sleeping starts by [?]'},
            {'heading': 'Two', 'line': '- [Provisional] A rule'},
            {'heading': 'Two', 'line': '- [Conflict] A or B?'},
        ])

    def test_finds_a_tag_in_a_table_cell_once(self):
        items = audit.parse_open_items('# One\n| Poor | [Provisional] 0 | [Provisional] 1 |\n')
        self.assertEqual(len(items), 1)

    def test_skips_lines_with_no_tag_and_code_fences(self):
        self.assertEqual(audit.parse_open_items('# One\n- A settled rule\n```\n- [?] an example\n```\n'), [])


class Check(unittest.TestCase):
    def errors(self, headings=HEADINGS, citations={CURVE: [TEST_FILE]}, rows=[row(CURVE, 'Partial', 'Not in play')]):
        return audit.check(headings, citations, rows)

    def test_valid_project_has_no_errors(self):
        self.assertEqual(self.errors(), [])

    def test_no_requirements_fails(self):
        self.assertTrue(self.errors(headings={}))

    def test_no_citations_fails(self):
        self.assertTrue(self.errors(citations={}, rows=[row(CURVE, 'Not started')]))

    def test_repeated_heading_fails(self):
        self.assertTrue(self.errors(headings={'Requirements/Arithmetic': ['curve', 'curve']}))

    def test_citation_of_a_missing_heading_fails(self):
        self.assertTrue(self.errors(citations={'Requirements/Arithmetic#gone': [TEST_FILE]}, rows=[row(CURVE, 'Not started')]))

    def test_row_for_a_missing_heading_fails(self):
        self.assertTrue(self.errors(rows=[row('Requirements/Arithmetic#gone', 'Not started')]))

    def test_unknown_status_fails(self):
        self.assertTrue(self.errors(rows=[row(CURVE, 'Finished')]))

    def test_repeated_row_fails(self):
        self.assertTrue(self.errors(rows=[row(CURVE, 'Partial', 'a'), row(CURVE, 'Partial', 'b')]))

    def test_done_needs_a_test(self):
        self.assertTrue(self.errors(rows=[row(RND, 'Done')]))

    def test_done_cannot_list_something_missing(self):
        self.assertTrue(self.errors(rows=[row(CURVE, 'Done', 'Not in play')]))

    def test_done_with_a_test_passes(self):
        self.assertEqual(self.errors(rows=[row(CURVE, 'Done')]), [])

    def test_partial_must_say_what_is_missing(self):
        self.assertTrue(self.errors(rows=[row(CURVE, 'Partial')]))

    def test_not_started_cannot_have_a_test(self):
        self.assertTrue(self.errors(rows=[row(CURVE, 'Not started')]))


if __name__ == '__main__':
    unittest.main()
