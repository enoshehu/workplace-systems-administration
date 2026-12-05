"""Check that every relative Markdown link and every 'Complete' evidence file exists."""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

LINK = re.compile(r"\]\(([^)#\s]+)(?:#[^)]*)?\)")
EVIDENCE = re.compile(r"\| `(assets/[^`]+)` \| Complete")


def main() -> int:
    files = subprocess.run(
        ["git", "ls-files", "*.md"], capture_output=True, text=True, check=True
    ).stdout.split()
    errors = []
    for name in files:
        path = Path(name)
        for target in LINK.findall(path.read_text(encoding="utf-8")):
            if target.startswith(("http://", "https://", "mailto:")):
                continue
            if not (path.parent / target).exists():
                errors.append(f"{name}: broken link {target}")
    index = Path("guide/evidence-index.md")
    for target in EVIDENCE.findall(index.read_text(encoding="utf-8")):
        if not (index.parent / target).exists():
            errors.append(f"{index}: evidence marked Complete but missing: {target}")
    for error in errors:
        print(error)
    print(f"checked {len(files)} Markdown files: {len(errors)} problem(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
