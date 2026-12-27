"""Physical page boundaries and disclosure validation."""
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[2]


def render(case="ai", pages=25, **options):
    cmd = ["typst", "compile", "--root", ".", "--ignore-system-fonts"]
    for key, value in dict(case=case, pages=pages, **options).items():
        cmd.extend(["--input", f"{key}={value}"])
    return subprocess.run(cmd + ["tests/pagination/paper.typ", "-"], cwd=ROOT, capture_output=True)


class Boundary(unittest.TestCase):
    def pages(self, *args, **kwargs):
        r = render(*args, **kwargs)
        self.assertEqual(r.returncode, 0, r.stderr.decode())
        self.assertEqual(r.stderr, b"")
        txt = subprocess.check_output(["pdftotext", "-layout", "-", "-"], input=r.stdout)
        return [" ".join(p.split()) for p in txt.decode().split("\f")[:-1]]

    def test_limits(self):
        for size in ("a4", "us-letter"):
            for case in ("ai", "break"):
                p = self.pages(case, size=size)
                self.assertEqual(len(p), 27)
                for i, page in enumerate(p, start=1):
                    self.assertIn("0076543", page[:140])
                    if i == 1:
                        self.assertNotIn("Page 1", page[:140])
                    elif i <= 25:
                        self.assertIn(f"Page {i} of 25", page[:140])
                    else:
                        self.assertIn(f"Page {i}", page[:60])
                        self.assertNotIn(f"Page {i} of", page)
                for tool in ("Demo Editor", "Example Translator"):
                    self.assertIn(tool, p[24])
                    self.assertIn(tool, p[25])
                self.assertIn("[AI: 1]", p[24])
                self.assertIn("Report on Use of AI", p[25])
                self.assertIn("bikes are", p[25])
                self.assertIn("End of report.", p[26])
            for n in (1, 2, 25):
                p = self.pages("plain", n, size=size)
                self.assertEqual(len(p), n)
                self.assertNotIn("Page 1", p[0])
                if n > 1:
                    self.assertIn(f"Page {n} of {n}", p[-1])
                self.assertNotIn("Report on Use", p[-1])

    def test_invalid(self):
        for case, error in (("unknown", "other"), ("duplicate", "proof"),
                            ("uncited", "lang"), ("missing", "ai-references"),
                            ("double", "ai-references"), ("invalid", "queries"),
                            ("plain", "26"), ("ai", "26")):
            with self.subTest(case=case):
                r = render(case, 26 if case in ("plain", "ai") else 2)
                self.assertNotEqual(r.returncode, 0)
                self.assertIn(error, r.stderr.decode().splitlines()[0])

    def test_draft(self):
        self.assertIn("26", self.pages("plain", 26, mode="draft")[0])
        self.assertIn("Draft", self.pages("missing", 2, mode="draft")[0])


if __name__ == "__main__":
    unittest.main()
