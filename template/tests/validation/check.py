"""Run the checker against real PDFs, including deliberately broken headers."""
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from check_pdf import size_issue, inspect_pdf


def pdf(*args, code=None):
    entry = "-" if code else "tests/pagination/paper.typ"
    return subprocess.check_output(["typst", "compile", "--root", ".", *args, entry, "-"],
                                   cwd=ROOT, input=code)


class Checks(unittest.TestCase):
    def test_sizes(self):
        self.assertEqual([size_issue(n) for n in (19_999_999, 20_000_000, 24_999_999, 25_000_000)],
                         [None, "warning", "warning", "error"])

    def test_sample_submission(self):
        self.assertIn("example team number", str(inspect_pdf(pdf(), "0012345.pdf", "0012345").errors))
        sample = pdf(code=b'#import "lib.typ": mcm\n#show: mcm.with(contest: (team: "0076543", problem: "A"), paper: (title: [Transit]), summary: [Two bike stations open with six bikes each.])\n= Results')
        self.assertIn("tutorial content", str(inspect_pdf(sample, "0076543.pdf", "0076543").errors))

    def test_valid(self):
        for case in ("plain", "ai"):
            report = inspect_pdf(pdf("--input", f"case={case}"), "0076543.pdf", "0076543")
            self.assertEqual(report.errors, [])
            self.assertFalse(report.incomplete)

    def test_summary_only(self):
        document = pdf("--input", "case=plain", "--input", "pages=1")
        report = inspect_pdf(document, "0076543.pdf", "0076543")
        self.assertEqual(report.errors, [])
        self.assertIn("Solution 1 pages, additional report 0 pages.", report.facts)

    def test_reject_tutorial_title(self):
        document = pdf(code=b'''#import "lib.typ": mcm
#show: mcm.with(
  contest: (team: "0076543", problem: "A"),
  paper: (title: [Typst for MCM/ICM]),
  summary: [Sample.],
)
= Example
''')
        report = inspect_pdf(document, "0076543.pdf", "0076543")
        self.assertIn("Replace the example paper title.", report.errors)

    def test_name_and_metadata(self):
        bad = pdf(code=b'#set document(author:"Test Author")\n#set page(paper:"a5")\nHello')
        report = inspect_pdf(bad, "somefile.pdf", "0076543")
        for expected in ("Test Author", "0076543.pdf", "somefile.pdf", "paper size", "header"):
            self.assertIn(expected, str(report.errors))

    def test_bad_team(self):
        report = inspect_pdf(pdf(), "1234.pdf", "1234")
        self.assertIn("0076543", str(report.errors))
        self.assertIn("1234", str(report.errors))

    def test_extra_pages(self):
        p = pdf("--input", "case=plain", "--input", "pages=26", "--input", "mode=draft")
        self.assertIn("25", str(inspect_pdf(p, "0076543.pdf", "0076543").errors))

    def test_missing_tools(self):
        p = pdf()
        with patch("shutil.which", return_value=None):
            report = inspect_pdf(p, "0076543.pdf", "0076543")
            self.assertTrue(report.incomplete)
            self.assertIn("pdfinfo", str(report.incomplete))


if __name__ == "__main__":
    unittest.main()
