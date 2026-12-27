"""Preflight a Modern MCMThesis PDF with Poppler. Reads but never edits the PDF."""
import argparse
from dataclasses import dataclass, field
import os
from pathlib import Path
import re
import shutil
import subprocess


@dataclass
class Report:
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    incomplete: list[str] = field(default_factory=list)
    facts: list[str] = field(default_factory=list)

    def display(self):
        for name, items in (("INFO", self.facts), ("ERROR", self.errors),
                            ("WARNING", self.warnings), ("NOT CHECKED", self.incomplete)):
            for item in items:
                print(f"{name}  {item}")
        print("MANUAL  Check anonymity, English text, sources, AI records and problem-specific requirements.")
        return 1 if self.errors else 2 if self.incomplete else 0


def size_issue(n):
    return "error" if n >= 25_000_000 else "warning" if n >= 20_000_000 else None


def extract(report, data, program, *flags):
    if not shutil.which(program):
        report.incomplete.append(f"{program} unavailable. Install Poppler to run this check.")
        return None
    proc = subprocess.run([program, *flags], input=data, capture_output=True,
                          env=dict(os.environ, LC_ALL="C"))
    if proc.returncode:
        report.errors.append(f"{program} could not read the PDF: {proc.stderr.decode(errors='replace').strip()}")
        return None
    return proc.stdout.decode(errors="replace")


def check_info(report, info):
    author = re.search(r"^Author:[ \t]*(.+)$", info, re.M)
    if author and author[1].strip():
        report.errors.append(f"Author metadata must be empty. Found {author[1].strip()!r}.")
    sizes = re.findall(r"^Page\s+(\d+) size:\s+([\d.]+) x ([\d.]+)", info, re.M)
    count = re.search(r"^Pages:\s+(\d+)", info, re.M)
    if not count or len(sizes) != int(count[1]):
        report.incomplete.append("Could not verify every paper size.")
    for page, width, height in sizes:
        if not any(abs(float(width)-w) <= 1 and abs(float(height)-h) <= 1
                   for w, h in [(612, 792), (595.28, 841.89)]):
            report.errors.append(f"Unexpected paper size on page {page}: {width} x {height} pt.")


def check_text(report, text, team):
    pages = text.removesuffix("\f").split("\f")
    # The unnumbered Summary Sheet counts as page one.
    total = 1 if len(pages) == 1 else None
    if team == "0012345":
        report.errors.append("Replace the example team number in config.typ.")
    flat = " ".join(text.replace("\u00ad", "").split())
    for marker in ("Compile main.typ to see how the template", "Two bike stations open with six bikes each",
                   "assets/tables/transfers.csv", "assets/code/transfer.py",
                   "The spread operator in ..config", "Store the entry in references.bib",
                   "A leading + numbers each step", "State an upper bound with",
                   "Supply two cells per row", "assets/figures/pickups.typ"):
        if marker in flat:
            report.errors.append(f"Remove tutorial content containing {marker!r}.")
            break
    for n, page in enumerate(pages, 1):
        lines = [line.strip() for line in page.splitlines() if line.strip()]
        # Require the three-column header on the sheet, a single-line header later.
        head = " ".join(lines[:6 if n == 1 else 1])
        if n == 1:
            ident = re.search(r"Team Control Number.*?\b(\d+)\b", head)
            if "Summary Sheet" not in head or "Problem Chosen" not in head:
                report.errors.append("First page is missing the Summary Sheet header.")
            if "Your Paper Title" in page or "Typst for MCM/ICM" in page:
                report.errors.append("Replace the example paper title.")
            if re.search(r"(?m)^\s*Draft\s+(?:contest\.|summary |Keep the summary|Solution:|Place ai-|Missing AI)", page):
                report.errors.append("Draft diagnostics are visible in the PDF.")
        else:
            ident = re.search(r"\bTeam(?:\s*#\s*|\s+)(\d+)\b", head)
            match = re.search(r"\bPage\s+(\d+)(?:\s+of\s+(\d+))?\b", head)
            if n == 2 and match and match[2]:
                total = int(match[2])
                if not 2 <= total <= min(25, len(pages)):
                    report.errors.append(f"Solution has {total} pages. Limit is 25 and file has {len(pages)}.")
            if (not match or int(match[1]) != n or total is None
                    or match[2] != (str(total) if n <= total else None)):
                report.errors.append(f"Page header or denominator incorrect on page {n}.")
        if not ident or ident[1] != team:
            actual = ident[1] if ident else "missing"
            report.errors.append(f"Team header on page {n}: expected {team}, found {actual}.")
        if re.search(r"\b(?:TODO|FIXME|TBD)\b|insert (?:your|the) (?:exact|complete)", page, re.I):
            report.warnings.append(f"Check possible placeholder on page {n}.")
        if re.search(r"\b[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}\b", page):
            report.warnings.append(f"Check possible personal email address on page {n}.")
    if total and total <= len(pages):
        report.facts.append(f"Solution {total} pages, additional report {len(pages)-total} pages.")
        if total < len(pages) and "Report on Use of AI" not in pages[total]:
            report.incomplete.append("Confirm that all pages after the solution form a valid AI report.")


def inspect_pdf(data, filename, team):
    report = Report()
    if not re.fullmatch("[0-9]+", team):
        report.errors.append("Expected a numeric team number.")
    if filename != f"{team}.pdf":
        report.errors.append(f"Filename: expected {team}.pdf, found {filename}.")
    report.facts.append(f"{filename}, {len(data):,} bytes")
    status = size_issue(len(data))
    if status == "error":
        report.errors.append("File must be smaller than 25 MB.")
    elif status == "warning":
        report.warnings.append("File is at least 20 MB. Verify upload limit and consider compression.")
    info = extract(report, data, "pdfinfo", "-f", "1", "-l", "100000", "-")
    if info is not None:
        check_info(report, info)
    text = extract(report, data, "pdftotext", "-layout", "-", "-")
    if text is not None:
        check_text(report, text, team)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("team", help="Expected team control number, including leading zeros")
    args = parser.parse_args()
    try:
        return inspect_pdf(args.file.read_bytes(), args.file.name, args.team).display()
    except OSError as err:
        parser.error(str(err))


if __name__ == "__main__":
    raise SystemExit(main())
