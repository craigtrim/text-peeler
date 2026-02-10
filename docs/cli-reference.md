# CLI Reference

Text Peeler provides two ways to run extractions: Python CLI entry points (installed via pip/poetry) and a shell router script.

## Python CLI Entry Points

Each entry point maps to a single extractor. All are installed automatically with the package.

### text-peeler-detect

Analyze a PDF and recommend extractors.

```bash
text-peeler-detect <pdf> [--json]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF or EPUB |
| `--json` | Output full analysis as JSON instead of summary |

**Example:**

```bash
text-peeler-detect report.pdf
text-peeler-detect report.pdf --json
```

### text-peeler-native

Extract text from digital (text-based) PDFs.

```bash
text-peeler-native <pdf> [output] [--format txt|json|md]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `txt` (default), `json`, `md` |

### text-peeler-scanned

OCR scanned/image-only PDFs using Tesseract.

```bash
text-peeler-scanned <pdf> [output] [--format txt|json|md]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `txt` (default), `json`, `md` |

Requires Tesseract to be installed. Pages are rendered one at a time to avoid memory issues on large documents.

### text-peeler-mixed

Per-page routing between native text extraction and OCR.

```bash
text-peeler-mixed <pdf> [output] [--format txt|json|md]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `txt` (default), `json`, `md` |

Each page is checked for text density. Pages with sufficient text use native extraction; pages below the threshold are sent to OCR.

### text-peeler-tables

Extract tables using pdfplumber.

```bash
text-peeler-tables <pdf> [output] [--format json|csv|txt|md]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `json` (default), `csv`, `txt`, `md` |

### text-peeler-images

Extract embedded images with surrounding text context.

```bash
text-peeler-images <pdf> [output] [--format json|md|txt]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `json` (default), `md`, `txt` |

### text-peeler-forms

Extract fillable form fields.

```bash
text-peeler-forms <pdf> [output] [--format json|txt|md|csv]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--format` | Output format: `json` (default), `txt`, `md`, `csv` |

### text-peeler-epub

Extract chapters from EPUB files.

```bash
text-peeler-epub <epub> [output] [--format txt|json|md]
```

| Flag | Description |
|------|-------------|
| `<epub>` | Path to the input EPUB file |
| `output` | Optional output file path |
| `--format` | Output format: `txt` (default), `json`, `md` |

### text-peeler-ebook

Convert and extract text from legacy ebook formats (.mobi, .lit, .prc).

```bash
text-peeler-ebook <ebook> [output] [--format txt|json|md]
```

| Flag | Description |
|------|-------------|
| `<ebook>` | Path to the input ebook file |
| `output` | Optional output file path |
| `--format` | Output format: `txt` (default), `json`, `md` |

Requires [Calibre](https://calibre-ebook.com/) to be installed.

### text-peeler-ensemble

Run all recommended extractors and merge results.

```bash
text-peeler-ensemble <pdf> [output] [--extractors ...]
```

| Flag | Description |
|------|-------------|
| `<pdf>` | Path to the input PDF |
| `output` | Optional output file path |
| `--extractors` | Specific extractors to run (default: auto-detect) |

**Example:**

```bash
# Auto-detect and run everything
text-peeler-ensemble report.pdf

# Run specific extractors only
text-peeler-ensemble report.pdf --extractors native tables images
```

## Shell Router

The `extract.sh` script provides a unified entry point for all modes.

```bash
./extract.sh <mode> <input.pdf> [output] [--format fmt]
```

### Modes

| Mode | Maps to |
|------|---------|
| `native` | `text-peeler-native` |
| `scanned` | `text-peeler-scanned` |
| `mixed` | `text-peeler-mixed` |
| `tables` | `text-peeler-tables` |
| `images` | `text-peeler-images` |
| `forms` | `text-peeler-forms` |
| `detect` | `text-peeler-detect` |
| `ensemble` | `text-peeler-ensemble` |
| `auto` | Runs `detect`, then routes to the recommended extractor |

### Batch Extraction

The `extract-all.sh` script processes every PDF in a directory:

```bash
./extract-all.sh /path/to/pdfs /path/to/output
```
