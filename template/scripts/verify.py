"""Check the template and all three starter distributions."""
import subprocess
from pathlib import Path
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
if not __debug__:
    raise SystemExit("Tests require Python assertions.")
for suite in ("compilation", "components", "pagination", "validation"):
    subprocess.run([sys.executable, "-B", f"tests/{suite}/check.py"], cwd=root, check=True)
work = tempfile.mkdtemp(prefix="modern-mcmthesis-")
print("Integration files:", work, flush=True)
subprocess.run([sys.executable, "-B", "tests/integration/check.py", Path(work) / "test"],
               cwd=root, check=True)
