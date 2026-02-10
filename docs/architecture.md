# Architecture

Text Peeler follows a simple, flat architecture. Every extractor is a standalone Python script with its own `main()` and argparse CLI. There is no shared base class and no plugin system.

## Component Overview

```
extract.sh                      # Shell router
  |
  +-- detect.py                 # Analyze PDF, recommend extractors
  +-- ensemble.py               # Run multiple extractors, merge JSON
  +-- output_utils.py           # Shared txt/json/md/csv formatting
  +-- extractors/
        +-- native.py           # pymupdf text extraction
        +-- scanned.py          # pymupdf render + tesseract OCR
        +-- mixed.py            # per-page text density routing
        +-- tables.py           # pdfplumber table detection
        +-- images.py           # pymupdf image + context extraction
        +-- forms.py            # pymupdf form widget iteration
        +-- epub.py             # ebooklib chapter extraction
        +-- ebook.py            # Calibre ebook-convert wrapper
```

## Design Principles

### Standalone extractors

Each extractor in `extractors/` is a complete script. It imports its own dependencies, defines an `extract()` function for programmatic use, and exposes a `main()` function for CLI use. You can run any extractor directly without importing the rest of the package.

### No shared base class

Extractors do not inherit from a common base. They share only `output_utils.py` for formatting. This keeps each extractor self-contained and easy to understand in isolation.

### Shell routing

`extract.sh` is the primary entry point. It parses the mode argument and delegates to the correct Python script via `poetry run python`. The `auto` mode runs `detect.py` first to determine the best extractor, then re-invokes itself with the detected mode.

### Detection pipeline

`detect.py` uses two libraries in sequence:

1. **pymupdf**: text density, image count, form field count (per page)
2. **pdfplumber**: table count (per page)

It classifies the PDF as `digital`, `scanned`, or `mixed` based on the ratio of text-bearing pages to image-only pages. It then recommends extractors based on which content types are present.

### Ensemble mode

`ensemble.py` calls `detect.py` for analysis, then runs each recommended extractor. Results are merged into a single JSON document with the analysis metadata and each extractor's output keyed by name.

### Memory safety

The `scanned` extractor renders pages one at a time instead of loading the entire document into memory. This prevents OOM errors on large scanned PDFs.

## Data Flow

```
Input PDF
   |
   v
detect.py  ─────────────>  { analysis dict }
   |                              |
   v                              v
extract.sh (auto mode)     ensemble.py
   |                              |
   v                              v
single extractor           multiple extractors
   |                              |
   v                              v
output_utils.py            merged JSON output
   |
   v
txt / json / md / csv
```

## Adding a New Extractor

1. Create `extractors/your_extractor.py` with an `extract(path)` function and a `main()` entry point
2. Add a case to `extract.sh`
3. Register the extractor in `ensemble.py`'s `EXTRACTOR_MAP`
4. Add a CLI entry point in `pyproject.toml` under `[tool.poetry.scripts]`
5. Update `detect.py` if the new extractor should be auto-recommended
