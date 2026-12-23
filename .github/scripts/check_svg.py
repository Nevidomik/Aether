from pathlib import Path
import re
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[2]
BLOCKED_ELEMENTS = {"script", "foreignobject", "iframe", "object", "embed"}
URI_ATTRIBUTES = {"href", "src"}
BLOCKED_URI_PREFIXES = (
    "http:",
    "https:",
    "ftp:",
    "file:",
    "javascript:",
    "vbscript:",
    "//",
)
SAFE_DATA_IMAGE = re.compile(
    r"^data:image/(png|jpeg|gif|webp);base64,",
    re.IGNORECASE,
)
errors = []


def local_name(name):
    return name.rsplit("}", maxsplit=1)[-1].lower()


def report(svg_file, message):
    errors.append(f"{svg_file.relative_to(ROOT)}: {message}")


def unsafe_css(value):
    normalized = re.sub(r"[\s'\"\x00-\x1f]+", "", value).lower()

    return (
        "@import" in normalized
        or "url(http:" in normalized
        or "url(https:" in normalized
        or "url(//" in normalized
        or "url(javascript:" in normalized
        or "url(data:image/svg+xml" in normalized
        or "url(data:text/html" in normalized
    )


for svg_file in ROOT.rglob("*.svg"):
    try:
        source = svg_file.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as error:
        report(svg_file, error)
        continue

    source_lower = source.lower()

    if "<!doctype" in source_lower or "<!entity" in source_lower:
        report(svg_file, "DOCTYPE and ENTITY declarations are not allowed")

    try:
        root = ET.fromstring(source)
    except ET.ParseError as error:
        report(svg_file, f"invalid XML: {error}")
        continue

    if local_name(root.tag) != "svg":
        report(svg_file, "root element must be <svg>")

    for element in root.iter():
        element_name = local_name(element.tag)

        if element_name in BLOCKED_ELEMENTS:
            report(svg_file, f"element <{element_name}> is not allowed")

        if element_name == "style" and unsafe_css(element.text or ""):
            report(svg_file, "unsafe external reference in <style>")

        for attribute, value in element.attrib.items():
            attribute_name = local_name(attribute)
            normalized_value = re.sub(r"[\s\x00-\x1f]+", "", value).lower()

            if attribute_name.startswith("on"):
                report(
                    svg_file,
                    f"event attribute '{attribute_name}' is not allowed",
                )

            if attribute_name == "style" and unsafe_css(value):
                report(svg_file, "unsafe external reference in style attribute")

            if attribute_name not in URI_ATTRIBUTES:
                continue

            if normalized_value.startswith("data:"):
                if not SAFE_DATA_IMAGE.match(normalized_value):
                    report(
                        svg_file,
                        f"unsafe data URI in '{attribute_name}'",
                    )
                continue

            if normalized_value.startswith(BLOCKED_URI_PREFIXES):
                report(
                    svg_file,
                    f"external or unsafe URI in '{attribute_name}': {value}",
                )

if errors:
    print("Invalid or unsafe SVG files:")

    for error in errors:
        print(f"- {error}")

    raise SystemExit(1)

print("All SVG files are valid XML and passed safety checks.")
