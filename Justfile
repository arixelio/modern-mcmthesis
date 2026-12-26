default:
    @just --list

build:
    python3 -B template/scripts/paper.py build

watch:
    python3 -B template/scripts/paper.py watch

submit:
    python3 -B template/scripts/paper.py submit

check:
    python3 -B template/scripts/paper.py check

test:
    python3 -B template/scripts/verify.py

package:
    python3 -B template/scripts/package.py release

blank destination="my-paper":
    python3 -B template/scripts/package.py blank "{{destination}}"
