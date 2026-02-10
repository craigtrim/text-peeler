# Installation

## From PyPI

```bash
pip install text-peeler
```

Or with [Poetry](https://python-poetry.org/):

```bash
poetry add text-peeler
```

## From Source

```bash
git clone https://github.com/craigtrim/text-peeler.git
cd text-peeler
poetry install
```

## System Dependencies

Text Peeler uses several system-level tools for OCR and image processing. Not all are required for every mode.

### Tesseract (required for OCR modes)

Tesseract powers the `scanned` and `mixed` extraction modes.

**macOS:**
```bash
brew install tesseract
```

**Debian / Ubuntu:**
```bash
apt install tesseract-ocr
```

**Verify installation:**
```bash
tesseract --version
```

### Poppler (optional, for `pdf-to-img.sh`)

The `pdf-to-img.sh` helper uses Poppler's `pdftoppm` to convert PDF pages to images.

**macOS:**
```bash
brew install poppler
```

**Debian / Ubuntu:**
```bash
apt install poppler-utils
```

### Calibre (optional, for legacy ebook formats)

The `ebook` extractor uses Calibre's `ebook-convert` to handle `.mobi`, `.lit`, and `.prc` files.

**macOS:**
```bash
brew install calibre
```

**Debian / Ubuntu:**
```bash
apt install calibre
```

## Python Dependencies

All Python dependencies are managed through Poetry and declared in `pyproject.toml`:

| Package | Purpose |
|---------|---------|
| [pymupdf](https://pymupdf.readthedocs.io/) | Text, image, and form extraction; page rendering |
| [pdfplumber](https://github.com/jsvine/pdfplumber) | Table detection and extraction |
| [pytesseract](https://github.com/madmaze/pytesseract) | Python binding for Tesseract OCR |
| [Pillow](https://pillow.readthedocs.io/) | Image handling for OCR pipeline |
| [ocrmypdf](https://ocrmypdf.readthedocs.io/) | Optional deskew and cleanup for scanned pages |
| [ebooklib](https://github.com/aerkalov/ebooklib) | EPUB parsing |
| [beautifulsoup4](https://www.crummy.com/software/BeautifulSoup/) | HTML cleanup for ebook content |

## Troubleshooting

### `tesseract is not installed or it's not in your PATH`

Make sure Tesseract is installed and available:

```bash
which tesseract
tesseract --version
```

If you installed via Homebrew on macOS and it is still not found, run `brew link tesseract`.

### `ModuleNotFoundError: No module named 'fitz'`

This means pymupdf is not installed. Run:

```bash
pip install pymupdf
```

Or if using Poetry:

```bash
poetry install
```

### OCR output is garbled or empty

Scanned PDFs with unusual DPI or heavy skew may need preprocessing. Try running the document through `ocrmypdf` first:

```bash
ocrmypdf --deskew --clean input.pdf preprocessed.pdf
text-peeler-scanned preprocessed.pdf
```
