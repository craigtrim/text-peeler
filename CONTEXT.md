# Text Peeler

![Python](https://img.shields.io/badge/python-3.10%2B-blue?logo=python&logoColor=white)
![Poetry](https://img.shields.io/badge/poetry-managed-blueviolet?logo=poetry&logoColor=white)
![PyMuPDF](https://img.shields.io/badge/PyMuPDF-1.25%2B-green)
![pdfplumber](https://img.shields.io/badge/pdfplumber-0.11%2B-green)
![Tesseract](https://img.shields.io/badge/tesseract-OCR-orange?logo=google&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

PDF text, table, image, and form extraction toolkit. Each extractor is a standalone Python script with its own CLI, unified under a single bash entry point.

## Purpose

PDFs are opaque containers. The same `.pdf` file might hold selectable text, scanned page images, structured tables, embedded images, or fillable form fields -- often a mix of all five. Most extraction tools handle only one of these well, leaving you to figure out what kind of PDF you have and which tool to reach for.

Text Peeler solves this by providing a single entry point that can **detect** what a PDF contains, **route** to the right extraction strategy, and optionally **run all relevant extractors at once** (ensemble mode) to produce a unified JSON result. It is designed for batch processing pipelines, LLM ingestion workflows, and ad-hoc document analysis from the command line.

## When to Use This

- **Feeding PDFs into an LLM** -- extract clean text, tables, and form data as structured JSON or Markdown
- **Batch document processing** -- point `extract.sh` at a directory of mixed PDFs and let auto-detection handle routing
- **Data extraction from scanned documents** -- OCR pipeline with per-page text density checks to avoid re-OCRing pages that already have text
- **Table scraping** -- pull tabular data out of PDFs as CSV or JSON without manual copy-paste
- **Document auditing** -- use `detect` mode to quickly characterize a PDF's structure without extracting anything

## Features

- **Auto-detection** -- analyzes text density, image coverage, table geometry, and form fields to classify the PDF and route to the best extractor
- **Ensemble mode** -- runs all relevant extractors in a single pass, merges output into one JSON document
- **Six extractors** -- native text, scanned OCR, mixed (per-page routing), tables, images, form fields
- **Multiple output formats** -- txt, json, md, csv (availability varies by extractor)
- **Memory-safe** -- renders scanned pages one at a time to avoid OOM on large documents
- **No shared base class** -- each extractor is a standalone script; shared formatting lives in `output_utils.py`

## Quick Start

### Prerequisites

- Python 3.10+
- [Poetry](https://python-poetry.org/)
- [Tesseract](https://github.com/tesseract-ocr/tesseract) (for OCR modes: `brew install tesseract`)
- [Poppler](https://poppler.freedesktop.org/) (for `pdf-to-img.sh`: `brew install poppler`)

### Install

```bash
poetry install
```

### Usage

```bash
./extract.sh <mode> <input.pdf> [output] [--format txt|json|md|csv]
```

### Examples

```bash
# Extract text from a digital PDF
./extract.sh native document.pdf

# Auto-detect PDF type and extract
./extract.sh auto document.pdf

# Extract tables as CSV
./extract.sh tables document.pdf output.csv --format csv

# Extract images with metadata as JSON
./extract.sh images document.pdf --format json

# Analyze a PDF without extracting
./extract.sh detect document.pdf

# Run all relevant extractors, merge results
./extract.sh ensemble document.pdf results.json
```

## Modes

| Mode | Description |
|------|-------------|
| `native` | Digital/text-based PDFs |
| `scanned` | Image-only PDFs (OCR) |
| `mixed` | Per-page native/OCR detection |
| `tables` | Table extraction |
| `images` | Image extraction + surrounding text |
| `forms` | Form field extraction |
| `auto` | Detect PDF type, route to best extractor |
| `ensemble` | Run all relevant extractors, merge JSON |
| `detect` | Analyze PDF and print recommendations |

## Output Formats

| Extractor | Default | Supported |
|-----------|---------|-----------|
| native | txt | txt, json, md |
| scanned | txt | txt, json, md |
| mixed | txt | txt, json, md |
| tables | json | json, csv, txt, md |
| images | json | json, md, txt |
| forms | json | json, txt, md, csv |

## Architecture

```
text-peeler/
├── extract.sh              # Bash router entry point
├── pdf-to-img.sh           # PDF to image converter (poppler)
├── detect.py               # PDF analysis + extractor recommendation
├── ensemble.py             # Multi-extractor runner + JSON merger
├── output_utils.py         # Shared txt/json/md/csv formatting
└── extractors/
    ├── native.py            # pymupdf text extraction
    ├── scanned.py           # pymupdf rendering + tesseract OCR
    ├── mixed.py             # per-page text density routing
    ├── tables.py            # pdfplumber table detection
    ├── images.py            # pymupdf image + context extraction
    └── forms.py             # pymupdf widget iteration
```

- Each extractor is self-contained with its own `main()` + argparse CLI
- `extract.sh` delegates to Python via `poetry run`
- `detect.py` uses pymupdf for text/image/form analysis and pdfplumber for table detection
- No shared base class -- just shared `output_utils` for formatting

## Dependencies

| Package | Purpose |
|---------|---------|
| [pymupdf](https://pymupdf.readthedocs.io/) | Text extraction, image extraction, page rendering, form widgets |
| [pdfplumber](https://github.com/jsvine/pdfplumber) | Table detection and extraction |
| [pytesseract](https://github.com/madmaze/pytesseract) + [Pillow](https://pillow.readthedocs.io/) | OCR for scanned pages |
| [ocrmypdf](https://ocrmypdf.readthedocs.io/) | Optional preprocessing (deskew, clean) for scanned PDFs |
