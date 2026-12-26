"""Exercise a staged Typst package and a standalone starter in a new test folder."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts/package.py"


def run(*args, cwd, env, data=None):
    result = subprocess.run(args, cwd=cwd, env=env, input=data, capture_output=True)
    # Typst init writes its normal success message to stderr.
    if result.returncode or (result.stderr and args[:2] != ("typst", "init")):
        raise RuntimeError(f"{args}: {result.stderr.decode()}")
    return result.stdout


def main(work):
    work.mkdir(exist_ok=False)
    env = dict(os.environ, TYPST_PACKAGE_PATH=str(work / "packages"),
               TYPST_PACKAGE_CACHE_PATH=str(work / "cache"))
    # Local-only checks. A missing package must not fall through to the network.
    env.update(HTTPS_PROXY="http://127.0.0.1:1", https_proxy="http://127.0.0.1:1",
               NO_PROXY="", no_proxy="")
    env["TMPDIR"] = str(work)
    args = dict(cwd=work, env=env)
    sys.path.insert(0, str(SCRIPT.parent))
    from package import files
    assets = work / "assets"
    assets.mkdir()
    for name in ("data.csv", ".private.csv", "figure.svg", "tmp.bak", "old.zip", "~data.csv"):
        (assets / name).touch()
    assert {str(path) for path, _ in files(assets)} == {"data.csv", "figure.svg"}
    blank = work / "blank"
    run(sys.executable, "-B", SCRIPT, "blank", blank, **args)
    run(sys.executable, "-B", "template/scripts/paper.py", "build", cwd=blank, env=env)
    assert (blank / "output/draft/main.pdf").is_file()
    assert not any((blank / "assets").rglob("*.*"))
    assert not (blank / "template/guide.typ").exists()
    repeated = subprocess.run([sys.executable, "-B", SCRIPT, "blank", blank],
                              capture_output=True, **args)
    assert repeated.returncode != 0 and b"never overwritten" in repeated.stderr
    # A real paper with a different title and no outline must work in every mode.
    (blank / "config.typ").write_text(
        '#let config = (mode: "contest", contest: (team: "0076543", problem: "B"), '
        'paper: (title: [Transit]), layout: (show-outline: false,))')
    incomplete = subprocess.run([sys.executable, "-B", "template/scripts/paper.py", "build"],
                                cwd=blank, env=env, capture_output=True)
    assert incomplete.returncode and b"summary is missing" in incomplete.stderr
    (blank / "sections/summary.typ").write_text("We served 35 of 40 requests.")
    (blank / "sections/introduction.typ").write_text("= Findings\nOur results.")
    for action in ("build", "submit", "check"):
        run(sys.executable, "-B", "template/scripts/paper.py", action, cwd=blank, env=env)
    original = run("typst", "compile", "main.typ", "-", cwd=ROOT.parent, env=env)
    reference = run("pdftotext", "-layout", "-", "-", data=original, **args)
    version = run(sys.executable, "-B", SCRIPT, "stage", work / "packages", **args).decode().strip()
    assert version.startswith("@preview/modern-mcmthesis:")
    run("typst", "init", version, "initialized", **args)

    for flavor in ("offline", "starter"):
        archive = work / (flavor + ".zip")
        run(sys.executable, "-B", SCRIPT, flavor, archive, **args)
        with ZipFile(archive) as bundle:
            bundle.extractall(work / flavor)
    for name in ("initialized", "offline", "starter"):
        project = work / name
        assert (project / "main.typ").is_file()
        assert not (project / "tests").exists()
        assert not (project / "docs").exists()
        assert not any(project.glob("*.pdf"))
        assert not (project / "src").exists()
        assert (project / "LICENSE").is_file()
        imports = (project / "imports.typ").read_text()
        assert (project / "template/lib.typ").is_file() == (name == "offline")
        local = dict(env)
        if name == "offline":
            assert "@preview" not in imports
            local["TYPST_PACKAGE_PATH"] = str(work / "empty")
            local["TYPST_PACKAGE_CACHE_PATH"] = str(work / "empty-cache")
        else:
            assert version in imports
        pdf = run("typst", "compile", "main.typ", "-",
                  cwd=project, env=local)
        text = run("pdftotext", "-layout", "-", "-", data=pdf, **args)
        assert text == reference, f"{name} does not match the root paper"
        # Simulate a team importing the shared library from a separate paper,
        # without editing the freshly initialized sources.
        minimal = b'''#import "imports.typ": mcm
#show: mcm.with(contest: (team: "0076543", problem: "B"), summary: [We serve 35 of 40 requests.])
= Introduction
Our results.
'''
        checked = run("typst", "compile", "--root", ".",
                      "--input", "mode=contest", "-", "-", data=minimal,
                      cwd=project, env=local)
        filled = run("pdftotext", "-layout", "-", "-", data=checked, **args)
        assert b"35 of 40" in filled and b"Draft" not in filled
        if name != "initialized":
            assert (project / "Justfile").is_file()
            assert (project / "template/scripts/check_pdf.py").is_file()
            run(sys.executable, "-B", "template/scripts/paper.py", "build", cwd=project, env=local)
            assert (project / "output/draft/main.pdf").is_file()
            # Create a separate tiny project whose config is independent from the template.
            target = work / (name + "-filled")
            target.mkdir()
            for file in ("imports.typ", "template"):
                item = project / file
                if item.exists():
                    if item.is_dir():
                        shutil.copytree(item, target / file)
                    else:
                        shutil.copyfile(item, target / file)
            (target / "main.typ").write_bytes(minimal)
            (target / "config.typ").write_text(
                '#let config = (contest: (team: "0076543", problem: "B"), paper: (title: [Transit]))',
                encoding="utf-8")
            for action in ("submit", "check"):
                run(sys.executable, "-B", "template/scripts/paper.py", action, cwd=target, env=local)
            assert (target / "output/submission/0076543.pdf").is_file()
        print(name, "OK", project)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("directory", type=Path, help="New subdirectory under your test workspace")
    main(parser.parse_args().directory.resolve())
