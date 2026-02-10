"""Extract text from mixed PDFs (some pages digital, some scanned).

Uses text density to decide per-page whether to use native extraction or OCR.
"""

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import fitz  # pymupdf
import pytesseract
from PIL import Image

from output_utils import output_to_file_or_stdout

# Pages with fewer characters than this are considered scanned/image-only.
TEXT_DENSITY_THRESHOLD = 50


def extract(pdf_path: str, dpi: int = 300, threshold: int = TEXT_DENSITY_THRESHOLD) -> list[dict]:
    """Return list of page dicts, choosing native or OCR per page."""
    results = []
    with fitz.open(pdf_path) as doc:
        for i, page in enumerate(doc, start=1):
            native_text = page.get_text("text").strip()

            if len(native_text) >= threshold:
                method = "native"
                text = page.get_text("text")
            else:
                method = "ocr"
                mat = fitz.Matrix(dpi / 72, dpi / 72)
                pix = page.get_pixmap(matrix=mat)
                img = Image.frombytes("RGB", [pix.width, pix.height], pix.samples)
                text = pytesseract.image_to_string(img)
                del pix

            results.append({"page": i, "method": method, "text": text})
    return results


def main():
    parser = argparse.ArgumentParser(description="Extract text from mixed PDFs")
    parser.add_argument("pdf", help="Path to input PDF")
    parser.add_argument("output", nargs="?", default=None, help="Output file path")
    parser.add_argument("--format", choices=["txt", "json", "md"], default="txt",
                        dest="fmt", help="Output format (default: txt)")
    parser.add_argument("--dpi", type=int, default=300, help="Render DPI (default: 300)")
    args = parser.parse_args()

    pages = extract(args.pdf, dpi=args.dpi)

    if args.fmt == "json":
        data = {"extractor": "mixed", "pages": pages}
    else:
        data = pages

    output_to_file_or_stdout(data, args.fmt, args.output)


if __name__ == "__main__":
    main()
