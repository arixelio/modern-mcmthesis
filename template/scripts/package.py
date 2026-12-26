"""Stage a local Typst package or export a starter from the root paper."""
import argparse
import hashlib
import subprocess
from pathlib import Path
import tomllib
from zipfile import ZipFile, ZIP_DEFLATED

TEMPLATE = Path(__file__).resolve().parents[1]
ROOT = TEMPLATE.parent
MANIFEST = tomllib.loads((TEMPLATE / "typst.toml").read_text(encoding="utf-8"))
NAME = MANIFEST["package"]["name"]
VERSION = MANIFEST["package"]["version"]
SPEC = f"@preview/{NAME}:{VERSION}"


def files(directory):
    if directory.is_symlink():
        raise ValueError(f"Cannot package a linked directory: {directory}")
    for path in sorted(directory.rglob("*")):
        relative = path.relative_to(directory)
        if any(part.startswith((".", "~", "#")) or part in {"__pycache__", "node_modules"}
               for part in relative.parts):
            continue
        if any(part.lower().endswith((".tmp", ".bak", ".old", ".swp", ".temp"))
               for part in relative.parts):
            continue
        if path.is_symlink() or not path.is_file() or path.name.endswith("~"):
            continue
        if directory.name == "assets" and path.suffix.lower() not in {
            ".typ", ".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".pdf",
            ".csv", ".tsv", ".json", ".yaml", ".yml", ".toml", ".xml", ".txt",
            ".py", ".r", ".m", ".jl", ".cpp", ".c", ".h", ".rs", ".java", ".js",
        }:
            continue
        yield relative, path.read_bytes()


def library():
    yield Path("LICENSE"), (ROOT / "LICENSE").read_bytes()
    yield Path("lib.typ"), (TEMPLATE / "lib.typ").read_bytes()
    for module in ("components", "contest", "core", "layout", "styles"):
        for path, data in files(TEMPLATE / module):
            if path.suffix == ".typ":
                yield Path(module) / path, data


def paper(offline=False):
    yield Path("LICENSE"), (TEMPLATE / "LICENSE-MIT-0").read_bytes()
    yield Path("README.md"), (TEMPLATE / "README.md").read_bytes()
    yield Path("template/guide.typ"), (TEMPLATE / "guide.typ").read_bytes()
    for name in ("main.typ", "config.typ", "imports.typ", "references.bib"):
        if name == "references.bib" and not (ROOT / name).exists():
            continue
        data = (ROOT / name).read_bytes()
        if name == "imports.typ" and not offline:
            target = b'"template/lib.typ"'
            if data.count(target) != 1:
                raise ValueError("Expected one local library import in imports.typ")
            data = data.replace(target, f'"{SPEC}"'.encode())
        yield Path(name), data
    for directory in ("sections", "assets"):
        for path, data in files(ROOT / directory):
            if path.suffix == ".typ" or directory == "assets":
                yield Path(directory) / path, data


def stage(packages):
    base = packages / "preview" / NAME / VERSION
    base.mkdir(parents=True, exist_ok=False)
    (base / "README.md").write_bytes((TEMPLATE / "README.md").read_bytes())
    (base / "typst.toml").write_bytes((TEMPLATE / "typst.toml").read_bytes())
    subprocess.run(["typst", "compile", "--pages", "1", "--ppi", "145",
                    "main.typ", base.resolve() / "thumbnail.png"], cwd=ROOT, check=True)
    for directory, entries in ((base, library()), (base / MANIFEST["template"]["path"], paper())):
        for path, data in entries:
            output = directory / path
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_bytes(data)
    print(SPEC)


def writing_tools(offline):
    recipes = (ROOT / "Justfile").read_text().split("\ntest:", 1)[0]
    yield Path("Justfile"), recipes.encode()
    settings = ROOT / ".vscode/settings.json"
    if settings.is_file() and not settings.is_symlink():
        yield settings.relative_to(ROOT), settings.read_bytes()
    for name in ("paper.py", "check_pdf.py"):
        yield Path("template/scripts") / name, (TEMPLATE / "scripts" / name).read_bytes()
    if offline:
        for path, data in library():
            yield Path("template") / path, data
    else:
        yield Path("template/LICENSE"), (ROOT / "LICENSE").read_bytes()


def starter(destination, offline=False):
    with ZipFile(destination, mode="x", compression=ZIP_DEFLATED) as archive:
        for entries in (paper(offline), writing_tools(offline)):
            for path, data in entries:
                archive.writestr(path.as_posix(), data)


def blank(destination):
    """Create a separate paper without copying the author's text or data."""
    destination.mkdir(parents=True, exist_ok=False)
    for path, data in writing_tools(True):
        target = destination / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
    for directory in ("sections", "assets/code", "assets/figures", "assets/tables"):
        (destination / directory).mkdir(parents=True)
    (destination / "README.md").write_text("""# Writing your paper

Set your team number, problem and title in `config.typ`. Write the summary in
`sections/summary.typ` and the introduction in `sections/introduction.typ`.
Add chapters with `#include` in `main.typ`. Run `python3 -B template/scripts/paper.py build`
to create `output/draft/main.pdf`. Use `submit` for local validation and export.
""")
    (destination / "LICENSE").write_bytes((TEMPLATE / "LICENSE-MIT-0").read_bytes())
    (destination / ".gitignore").write_text("/output/\n/*.pdf\n")
    (destination / "imports.typ").write_text('#import "template/lib.typ": *\n')
    (destination / "config.typ").write_text("""#let config = (
  mode: "draft",
  contest: (team: "", problem: "", year: 2027),
  paper: (title: [Your Paper Title], keywords: ()),
  layout: (show-outline: true,),
)
""")
    (destination / "main.typ").write_text("""#import "imports.typ": mcm, ai-references
#import "config.typ": config
#import "sections/ai-report.typ": tools
#show: mcm.with(..config, summary: include "sections/summary.typ", ai-report: tools)

#include "sections/introduction.typ"
// #bibliography("references.bib", style: "ieee")
#ai-references()
""")
    (destination / "sections/summary.typ").write_text("// Write the summary here.\n")
    (destination / "sections/introduction.typ").write_text("= Introduction\n")
    (destination / "sections/ai-report.typ").write_text("#let tools = ()\n")
    (destination / "references.bib").touch()


def release(dest):
    dest.mkdir(parents=True, exist_ok=True)
    if any(dest.iterdir()):
        raise SystemExit(f"Choose an empty release directory. Found files in {dest}.")

    result = subprocess.run(["typst", "compile", "main.typ", "-"],
                            cwd=ROOT, capture_output=True)
    if result.returncode or result.stderr:
        raise SystemExit(result.stderr.decode())
    (dest / "tutorial.pdf").write_bytes(result.stdout)
    starter(dest / f"{NAME}-{VERSION}.zip")
    starter(dest / f"{NAME}-{VERSION}-offline.zip", offline=True)
    stage(dest / "packages")
    files = sorted(p for p in dest.rglob("*") if p.is_file())
    with (dest / "SHA256SUMS").open("x", encoding="utf-8", newline="\n") as fp:
        for path in files:
            digest = hashlib.sha256(path.read_bytes()).hexdigest()
            print(digest, " " + path.relative_to(dest).as_posix(), file=fp)
    print(dest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("stage", "offline", "starter", "blank", "release"))
    parser.add_argument("destination", type=Path, nargs="?")
    args = parser.parse_args()
    dest = args.destination
    if args.action == "release":
        release(dest or ROOT / "output/package")
    elif args.action == "blank":
        try:
            blank(dest or ROOT / "my-paper")
        except FileExistsError:
            parser.error("Choose a new directory. Existing projects are never overwritten.")
    elif dest is None:
        parser.error("A destination is required.")
    elif args.action == "stage":
        stage(dest)
    else:
        dest.parent.mkdir(parents=True, exist_ok=True)
        starter(dest, offline=args.action == "offline")
