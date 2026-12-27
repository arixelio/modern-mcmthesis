"""In-memory checks. No network access, package installation or generated files."""
from pathlib import Path
import subprocess
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
SAMPLE = "tests/compilation/paper.typ"


def compile_pdf(source=SAMPLE, **options):
    command = ["typst", "compile", "--root", ".", "--ignore-system-fonts"]
    for key, value in options.items():
        command.extend(["--input", f"{key}={value}"])
    return subprocess.run(command + [source, "-"], cwd=ROOT, capture_output=True)


def read_pages(data):
    text = subprocess.check_output(["pdftotext", "-layout", "-", "-"], input=data)
    return [" ".join(page.split()) for page in text.decode().split("\f") if page.strip()]


class PaperTests(unittest.TestCase):
    def render(self, source=SAMPLE, **options):
        result = compile_pdf(source, **options)
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual(result.stderr, b"")
        return result.stdout

    def test_custom_fonts(self):
        pdf = self.render(case="fonts")
        fonts = subprocess.check_output(["pdffonts", "-"], input=pdf)
        self.assertIn(b"NewCM", fonts)
        self.assertNotIn(b"DejaVu", fonts)
        self.assertNotIn(b"Libertinus", fonts)
        invalid = compile_pdf(case="bad-font")
        self.assertNotEqual(invalid.returncode, 0)
        self.assertIn(b"layout.fonts.code", invalid.stderr)

    def test_paragraph_positions(self):
        def positions(case):
            pdf = self.render(case=case)
            xml = subprocess.check_output(["pdftotext", "-bbox", "-", "-"], input=pdf)
            words = ET.fromstring(xml).findall(".//{*}word")
            return {w.text: float(w.get("xMin")) for w in words}

        flush = positions("flush")
        margin = flush["Keywords"]
        for case, indent in (("normal", 18), ("wide", 24), ("flush", 0)):
            with self.subTest(case=case):
                left = flush if case == "flush" else positions(case)
                for word in ("Test", "This", "Second", "After"):
                    self.assertAlmostEqual(left[word] - margin, indent, places=2, msg=word)
                self.assertAlmostEqual(left["Continuation"], margin, places=2)
                for word in ("Keywords", "Item", "Figure", "Chart", "Network"):
                    self.assertAlmostEqual(left[word], flush[word], places=2, msg=word)

    def test_summary_and_counter(self):
        for case, total in (("plain", 2), ("normal", 3), ("extra", 4)):
            with self.subTest(case=case):
                pages = read_pages(self.render(case=case))
                self.assertEqual(len(pages), total)
                for number, page in enumerate(pages, 1):
                    if number == 1:
                        self.assertNotIn("Page 1", page[:150])
                    else:
                        self.assertTrue(page.startswith(f"Team 0012345 Page {number} of {total}"), page[:80])
                    self.assertIn("0012345", page[:150])
                for word in ("Problem Chosen", "2027", "Summary Sheet", "Transit Model",
                             "Test summary.", "Keywords", "trains", "reliability"):
                    self.assertIn(word, pages[0])
                self.assertIn("This is the body.", pages[1 if case == "plain" else 2])
                self.assertEqual("Contents" in pages[1], case != "plain")

    def test_optional_front_matter(self):
        hidden = read_pages(self.render(case="hidden"))[0]
        self.assertNotIn("Transit Model", hidden)
        self.assertNotIn("Keywords", hidden)
        self.assertNotIn("Keywords", read_pages(self.render(case="empty"))[0])
        self.assertNotIn("Evidence", read_pages(self.render())[1])
        self.assertIn("Evidence", read_pages(self.render(case="deep"))[1])

    def test_paper_and_density(self):
        for size, width in (("us-letter", "612 x 792"), ("a4", "595.276 x 841.89")):
            for density in ("relaxed", "balanced", "compact"):
                with self.subTest(size=size, density=density):
                    pdf = self.render(size=size, density=density)
                    info = subprocess.check_output(["pdfinfo", "-"], input=pdf).decode()
                    self.assertIn(width, info)
                    self.assertEqual(len(read_pages(pdf)), 3)
                    self.assertNotRegex(info, r"(?m)^Author:[ \t]*\S")
                    pixels = subprocess.check_output(
                        ["pdftoppm", "-singlefile", "-scale-to", "450", "-"],
                        input=pdf).split(b"\n", 3)[-1]
                    self.assertEqual(pixels[::3], pixels[1::3])
                    self.assertEqual(pixels[::3], pixels[2::3])

    def test_invalid_configuration(self):
        for option, diagnostic in (
            (dict(mode="print"), "mode"), (dict(case="team"), "contest.team"),
            (dict(case="problem"), "contest.problem"), (dict(case="year"), "contest.year"),
            (dict(case="missing"), "summary"), (dict(case="typo"), "layout.colour"),
            (dict(case="long"), "1 page"), (dict(density="dense"), "layout.density"),
            (dict(size="a3"), "layout.paper-size"),
            (dict(case="negative"), "layout.first-line-indent"),
            (dict(case="unitless"), "layout.first-line-indent"),
        ):
            with self.subTest(option=option):
                result = compile_pdf(**option)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(diagnostic, result.stderr.decode().splitlines()[0])

    def test_draft_override(self):
        for case in ("problem", "missing", "long"):
            pages = read_pages(self.render(case=case, mode="draft"))
            self.assertIn("Draft", pages[0])
            if case == "long":
                self.assertIn("End of summary", pages[1])

    def test_tutorial_previews(self):
        # A team's own chapters can legitimately refer to other chapters.
        for section in (ROOT.parent / "sections").glob("*.typ"):
            if '"../template/guide.typ"' not in section.read_text(encoding="utf-8"):
                continue
            with self.subTest(section=section.name):
                result = subprocess.run(["typst", "compile", "--root", ".", section, "-"],
                                        cwd=ROOT.parent, capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr.decode())
                self.assertEqual(result.stderr, b"")

    def test_root_paper(self):
        result = subprocess.run(["typst", "compile", "main.typ", "-"],
                                cwd=ROOT.parent, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertTrue(result.stdout.startswith(b"%PDF"))

    def test_references_heading(self):
        pages = read_pages(self.render(case="references"))
        self.assertIn("References", pages[1])
        self.assertIn("References [1]", " ".join(pages[2:]))

    def test_comments_are_not_a_summary(self):
        self.assertIn("summary is missing", read_pages(self.render(case="comments", mode="draft"))[0])
        result = compile_pdf(case="comments")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("summary is missing", result.stderr.decode())


if __name__ == "__main__":
    unittest.main()
