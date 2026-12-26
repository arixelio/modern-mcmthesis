"""Local draft and submission commands. Never sends or uploads a paper."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys
from check_pdf import inspect_pdf

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["watch", "build", "check", "submit"])
    args = parser.parse_args()
    draft = args.action in ("watch", "build")
    filename = ROOT / "output/draft/main.pdf"
    if not draft:
        team = json.loads(subprocess.check_output(
            ["typst", "eval", '{import "config.typ": config; config.contest.team}'], cwd=ROOT))
        if not isinstance(team, str) or not re.fullmatch("[0-9]+", team):
            parser.error("Set contest.team to a string of digits in config.typ.")
        if set(team) == {"0"}:
            parser.error("Replace the placeholder contest.team in config.typ with the registered team number.")
        filename = ROOT / "output/submission" / (team + ".pdf")
    if args.action == "check":
        if not filename.is_file():
            parser.error(f"No submission at {filename}. Run submit first.")
        return inspect_pdf(filename.read_bytes(), filename.name, team).display()

    command = ["typst", "watch" if args.action == "watch" else "compile",
               "--root", "."]
    if not draft:
        command.extend(["--input", "mode=contest"])
    command.append("main.typ")
    if draft:
        filename.parent.mkdir(parents=True, exist_ok=True)
        return subprocess.call([*command, filename], cwd=ROOT)
    # Validate before writing. Failed compilations never replace a working submission.
    compiled = subprocess.run([*command, "-"], cwd=ROOT, stdout=subprocess.PIPE)
    if compiled.returncode:
        return compiled.returncode
    status = inspect_pdf(compiled.stdout, filename.name, team).display()
    if status:
        return status
    if filename.exists():
        parser.error(f"{filename} already exists. Archive it before exporting again.")
    filename.parent.mkdir(parents=True, exist_ok=True)
    with filename.open("xb") as fp:
        fp.write(compiled.stdout)
    print(filename)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
