#!/usr/bin/env python3
"""OCR Kindle screenshot images to cleaned text files.

Usage:
    ./kindle-ocr.py <image_dir> [output_dir]

Strips repeated Kindle headers (book title) and footers
(e.g. "5 minutes left in chapter", "42%").
"""

import os
import re
import subprocess
import sys

# --- re-exec under poetry venv if needed ---
if "KINDLE_OCR_IN_VENV" not in os.environ:
    script_dir = os.path.dirname(os.path.abspath(__file__))
    venv_python = subprocess.check_output(
        ["poetry", "env", "info", "--executable"],
        cwd=script_dir, text=True,
    ).strip()
    os.environ["KINDLE_OCR_IN_VENV"] = "1"
    os.execv(venv_python, [venv_python] + sys.argv)
from collections import Counter
from pathlib import Path

import pytesseract
from PIL import Image

# Hardcoded Kindle UI lines (exact match after stripping)
KINDLE_UI_LITERALS = {
    "Kindle",
    "Learning reading speed",
}

# Kindle UI regex patterns (matched against stripped lines)
KINDLE_UI_PATTERNS = [
    re.compile(r"^\s*\d+\s*%\s*$"),                          # "42%"
    re.compile(r".*\d+\s*minutes?\s+left\s+in\s+", re.I),    # "5 minutes left in chapter"
    re.compile(r"^\s*location\s+\d+", re.I),                  # "Location 1234"
    re.compile(r"^\s*page\s+\d+\s*(of\s+\d+)?\s*$", re.I),   # "Page 12 of 300"
]


def ocr_image(path: Path) -> str:
    img = Image.open(path)
    return pytesseract.image_to_string(img)


def detect_repeated_lines(text: str, num_pages: int) -> set[str]:
    """Find lines repeated often enough to be Kindle UI artifacts.

    A line is considered an artifact if it appears on >10% of pages
    and is short (<120 chars). Returns a set of stripped line strings.
    """
    line_counts: Counter[str] = Counter()
    for raw_line in text.splitlines():
        stripped = raw_line.strip()
        if stripped and len(stripped) < 120:
            line_counts[stripped] += 1

    threshold = max(5, int(num_pages * 0.10))
    artifacts: set[str] = set()
    for line, count in line_counts.most_common():
        if count < threshold:
            break
        # skip lines that look like real content (long, mixed case, etc.)
        # artifacts tend to be short and repeated far more than any content line
        artifacts.add(line)

    return artifacts


def clean_combined(text: str, num_pages: int) -> str:
    """Post-process combined text: auto-detect and strip Kindle artifacts."""
    artifacts = detect_repeated_lines(text, num_pages)

    if artifacts:
        print(f"  detected {len(artifacts)} artifact pattern(s):")
        for a in sorted(artifacts, key=lambda x: -len(x)):
            print(f"    - \"{a}\"")

    lines = text.splitlines()
    cleaned: list[str] = []

    for line in lines:
        stripped = line.strip()

        # skip auto-detected repeated artifacts
        if stripped in artifacts:
            continue

        # skip hardcoded Kindle UI literals
        if stripped in KINDLE_UI_LITERALS:
            continue

        # skip Kindle UI regex patterns
        if any(p.match(stripped) for p in KINDLE_UI_PATTERNS):
            continue

        cleaned.append(line)

    # collapse runs of 3+ blank lines into 2
    result: list[str] = []
    blank_run = 0
    for line in cleaned:
        if not line.strip():
            blank_run += 1
            if blank_run <= 2:
                result.append(line)
        else:
            blank_run = 0
            result.append(line)

    return "\n".join(result).strip()


def main():
    if len(sys.argv) < 2:
        print(f"usage: {sys.argv[0]} <image_dir> [output_dir]", file=sys.stderr)
        sys.exit(1)

    image_dir = Path(sys.argv[1])
    output_dir = Path(sys.argv[2]) if len(sys.argv) > 2 else image_dir.parent / f"{image_dir.name}-text"

    if not image_dir.is_dir():
        print(f"error: {image_dir} is not a directory", file=sys.stderr)
        sys.exit(1)

    images = sorted(
        p for p in image_dir.iterdir()
        if p.suffix.lower() in {".jpg", ".jpeg", ".png", ".tiff"}
    )

    if not images:
        print(f"error: no images found in {image_dir}", file=sys.stderr)
        sys.exit(1)

    print(f"OCR: {len(images)} images from {image_dir}")

    # pass 1: OCR all pages
    raw_pages: list[str] = []
    for i, img_path in enumerate(images, 1):
        print(f"  [{i}/{len(images)}] {img_path.name}", end="", flush=True)
        text = ocr_image(img_path)
        raw_pages.append(text)
        print(f"  ({len(text.split())} words)")

    # write per-page raw files and build combined
    output_dir.mkdir(parents=True, exist_ok=True)

    full_text_parts: list[str] = []
    for img_path, raw in zip(images, raw_pages):
        full_text_parts.append(raw.strip())
        out_path = output_dir / f"{img_path.stem}.txt"
        out_path.write_text(raw, encoding="utf-8")

    # build combined text, then clean Kindle artifacts
    combined_raw = "\n\n".join(full_text_parts)
    print(f"\n  cleaning Kindle artifacts...")
    combined_clean = clean_combined(combined_raw, num_pages=len(images))

    combined_path = output_dir / "_combined.txt"
    combined_path.write_text(combined_clean, encoding="utf-8")

    print(f"\n  {len(images)} pages -> {output_dir}")
    print(f"  combined -> {combined_path}")


if __name__ == "__main__":
    main()
