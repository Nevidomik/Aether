from pathlib import Path
import re


ROOT = Path(__file__).resolve().parents[2]
CONFIG_DIR = ROOT / "configs" / "mikrotik"
BASELINE = CONFIG_DIR / "crs328-baseline.rsc"

EXPECTED_VERSION = "# Target: RouterOS 7.24.2"

FORBIDDEN_PATTERNS = {
    "password": re.compile(r"\bpassword\s*=", re.IGNORECASE),
    "private key": re.compile(r"\bprivate-key\s*=", re.IGNORECASE),
    "token": re.compile(
        r"\b(?:token|access-token)\s*=",
        re.IGNORECASE,
    ),
    "software ID": re.compile(
        r"^\s*#?\s*software id\s*=",
        re.IGNORECASE | re.MULTILINE,
    ),
    "serial number": re.compile(
        r"^\s*#?\s*serial number\s*=",
        re.IGNORECASE | re.MULTILINE,
    ),
    "user configuration": re.compile(
        r"^\s*/user(?:\s|$)",
        re.IGNORECASE | re.MULTILINE,
    ),
    "private key block": re.compile(
        r"-----BEGIN .*PRIVATE KEY-----",
        re.IGNORECASE,
    ),
}

errors = []


def report(config_file, message):
    relative_path = config_file.relative_to(ROOT)
    errors.append(f"{relative_path}: {message}")


def line_number(content, position):
    return content.count("\n", 0, position) + 1


def check_structure(config_file, content):
    brace_balance = 0
    in_quote = False
    escaped = False

    for current_line, line in enumerate(content.splitlines(), start=1):
        for character in line:
            if escaped:
                escaped = False
                continue

            if character == "\\":
                escaped = True
                continue

            if character == '"':
                in_quote = not in_quote
                continue

            if character == "#" and not in_quote:
                break

            if in_quote:
                continue

            if character == "{":
                brace_balance += 1
            elif character == "}":
                brace_balance -= 1

                if brace_balance < 0:
                    report(
                        config_file,
                        f"unexpected closing brace at line {current_line}",
                    )
                    return

    if brace_balance != 0:
        report(config_file, "unbalanced braces")

    if in_quote:
        report(config_file, "unclosed quoted string")


for config_file in sorted(CONFIG_DIR.glob("*.rsc")):
    try:
        content = config_file.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as error:
        report(config_file, f"cannot read file: {error}")
        continue

    for description, pattern in FORBIDDEN_PATTERNS.items():
        for match in pattern.finditer(content):
            report(
                config_file,
                f"{description} at line "
                f"{line_number(content, match.start())}",
            )

    check_structure(config_file, content)


baseline_content = BASELINE.read_text(encoding="utf-8")

if EXPECTED_VERSION not in baseline_content:
    report(BASELINE, "target RouterOS version is missing or incorrect")

enable_position = baseline_content.rfind(
    "set bridge-main vlan-filtering=yes"
)
disable_position = baseline_content.rfind("vlan-filtering=no")

if enable_position == -1:
    report(BASELINE, "vlan-filtering is not enabled")
elif enable_position < disable_position:
    report(BASELINE, "vlan-filtering is disabled after being enabled")


if errors:
    print("Invalid or unsafe MikroTik configuration:")

    for error in errors:
        print(f"- {error}")

    raise SystemExit(1)

print("MikroTik configurations passed basic safety checks.")