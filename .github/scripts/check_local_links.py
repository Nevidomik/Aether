from pathlib import Path
import re
from urllib.parse import unquote


ROOT = Path(__file__).resolve().parents[2]

LINK_PATTERN = re.compile(r"!?\[[^\]]*]\(([^)]+)\)")

errors = []

for markdown_file in ROOT.rglob("*.md"):
    content = markdown_file.read_text(encoding="utf-8")

    for line_number, line in enumerate(content.splitlines(), start=1):
        for match in LINK_PATTERN.finditer(line):
            raw_target = match.group(1).strip()

            if raw_target.startswith("<"):
                target = raw_target[1:].split(">", maxsplit=1)[0]
            else:
                target = raw_target.split(maxsplit=1)[0]

            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue

            target = unquote(target.split("#", maxsplit=1)[0])

            if not target:
                continue

            if target.startswith("/"):
                destination = ROOT / target.lstrip("/")
            else:
                destination = markdown_file.parent / target

            destination = destination.resolve()

            try:
                destination.relative_to(ROOT)
            except ValueError:
                errors.append(
                    f"{markdown_file.relative_to(ROOT)}:{line_number}: "
                    f"path leaves repository: {target}"
                )
                continue

            if not destination.exists():
                errors.append(
                    f"{markdown_file.relative_to(ROOT)}:{line_number}: "
                    f"not found: {target}"
                )

if errors:
    print("Broken local Markdown links:")

    for error in errors:
        print(f"- {error}")

    raise SystemExit(1)

print("All local Markdown links are valid.")