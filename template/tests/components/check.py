"""Compile the components in isolation. Keep all generated PDFs in memory."""

from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]


def compile_pdf(filename="sample.typ", **options):
    args = ["typst", "compile", "--ignore-system-fonts", "--root", "."]
    for key, value in options.items():
        args.extend(["--input", f"{key}={value}"])
    result = subprocess.run(
        [*args, f"tests/components/{filename}", "-"], capture_output=True, cwd=ROOT,
    )
    assert result.returncode == 0 and not result.stderr, result.stderr.decode()
    return result.stdout


def read_pages(filename, **options):
    text = subprocess.check_output(
        ["pdftotext", "-layout", "-", "-"], input=compile_pdf(filename, **options)
    ).decode()
    return [" ".join(page.split()) for page in text.split("\f") if page.strip()]


def render(filename="sample.typ", **options):
    return " ".join(read_pages(filename, **options))


def check():
    normal = render()
    for expected in (
        "Assumption 1", "Justification", "Theorem 1.1", "Lemma 1.2",
        "Definition 2.1", "Proposition 2.2", "Corollary 2.3", "Example 2.4",
        "Inline heading text", "Input", "Output", "Algorithm 1", "Equation 1",
        "Stock", "Meaning", "Unit", "Market", "0.50", "32.57", "Simulated.", "Fixture.",
        "Dear Mayor,", "Subject", "See Assumption 1, Theorem 1.1, Lemma 1.2, Definition 2.1",
        "Compare Figure 2, Figure 2(a), Figure 2(b), Table 2, Listing 1, Figure 1, Figure 3",
        "Appendix links Appendix A, Figure A.1, Table A.1, Appendix B, Figure B.1",
    ):
        assert expected in normal, (expected, normal)
    assert normal.count("Team # 0012345") == 2, normal
    assert normal.count("Appendix A Data") == 2, normal
    assert "Date" not in normal and "next two lines" not in normal
    assert "ABCDEFGHIJKLMNOPQRSTUVWXYZ" * 5 + "0123456789" in normal.replace(" ", "")
    assert "(1)" in normal and "(2)" not in normal
    assert "Equation 3" in render(math="all")
    assert "(1)" not in render(math="none")
    assert "Compare Figure 3, Figure 3(a), Figure 3(b)" in render(insert="1")
    chapter = render(fig="chapter")
    assert "Preview Definition 2.1, Figure 2.1, Figure 2.1(b), Figure B.1, Lemma 2.5" in chapter, chapter
    assert "Lemma 2.5. Resumed." in chapter
    assert ("Compare Figure 2.1, Figure 2.1(a), Figure 2.1(b), Table 2.1, Listing 1, "
            "Figure 1.1, Figure 3.1") in chapter, chapter

    pages = read_pages("long.typ")
    assert any("Bar 0" in p and "Whole chart" in p for p in pages), pages[:2]
    assert sum("PANEL" in p for p in pages) > 1
    long = " ".join(pages)
    assert long.count("Meaning") > 1 and long.count("Route") > 1, long
    assert "sample-44" in long and long.count("FINISH") == 15, long
    assert long.count("PANEL") == 12

    pdf = compile_pdf(syntax="1")
    pixels = subprocess.check_output(
        ["pdftoppm", "-singlefile", "-scale-to", "600", "-"], input=pdf
    ).split(b"\n", 3)[-1]
    assert pixels[::3] == pixels[1::3] == pixels[2::3]
    print("Component checks passed.")


if __name__ == "__main__":
    check()
