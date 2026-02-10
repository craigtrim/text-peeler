# Use Case: Document Auditing

Characterize a PDF's structure and content types without extracting anything.

## The Problem

Before building a processing pipeline, you need to know what you are dealing with. Is the document digital or scanned? Does it have tables? Form fields? How many pages? Answering these questions usually means opening the PDF in a viewer and clicking through it manually.

## The Solution

Text Peeler's `detect` mode runs a fast analysis pass that classifies the document and reports its characteristics. No text is extracted, no OCR is run. You get a structural summary in seconds.

## Workflow

### Quick summary

```bash
text-peeler-detect report.pdf
```

```
Type: mixed
Pages: 50 (42 text, 8 scanned)
Images: 15  Tables: 4  Form fields: 0
Auto extractor: mixed
Recommended: mixed, tables, images
```

### Full JSON analysis

```bash
text-peeler-detect report.pdf --json
```

```json
{
  "pdf_path": "report.pdf",
  "page_count": 50,
  "pages_with_text": 42,
  "pages_without_text": 8,
  "total_chars": 125000,
  "total_images": 15,
  "total_tables": 4,
  "total_form_fields": 0,
  "pdf_type": "mixed",
  "auto_extractor": "mixed",
  "recommended_extractors": ["mixed", "tables", "images"]
}
```

## What Gets Analyzed

The detection pipeline checks five dimensions:

| Dimension | Method | Library |
|-----------|--------|---------|
| Text density | Character count per page, threshold at 50 chars | pymupdf |
| Images | Embedded image enumeration per page | pymupdf |
| Tables | Table boundary detection per page | pdfplumber |
| Form fields | Widget iteration per page | pymupdf |
| Document type | Ratio of text pages to scanned pages | Computed |

## Classification Rules

| Condition | Classification |
|-----------|---------------|
| All pages have text (>= 50 chars) | `digital` |
| No pages have text | `scanned` |
| Some pages have text, some do not | `mixed` |
| File extension is `.epub` | `epub` |

## Auditing a Document Collection

### Inventory by type

```bash
for pdf in /path/to/pdfs/*.pdf; do
  type=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['pdf_type'])")
  echo "$type  $(basename "$pdf")"
done
```

```
digital  quarterly-report.pdf
scanned  signed-contract.pdf
mixed    annual-review.pdf
digital  invoice-2024.pdf
```

### Find documents with tables

```bash
for pdf in /path/to/pdfs/*.pdf; do
  tables=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['total_tables'])")
  if [ "$tables" -gt 0 ]; then
    echo "$(basename "$pdf"): $tables tables"
  fi
done
```

### Find documents with form fields

```bash
for pdf in /path/to/pdfs/*.pdf; do
  forms=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['total_form_fields'])")
  if [ "$forms" -gt 0 ]; then
    echo "$(basename "$pdf"): $forms fields"
  fi
done
```

### Size estimation

Use `total_chars` to estimate document size before committing to extraction:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  chars=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['total_chars'])")
  echo "$(basename "$pdf"): ~$((chars / 4)) tokens"
done
```

Rough estimate: 4 characters per token for English text.

## Building a Processing Pipeline

Detection results drive downstream decisions:

```python
import json
import subprocess

def analyze(pdf_path):
    result = subprocess.run(
        ["text-peeler-detect", pdf_path, "--json"],
        capture_output=True, text=True
    )
    return json.loads(result.stdout)

# Triage a document
info = analyze("mystery.pdf")

if info["pdf_type"] == "scanned":
    # Route to OCR pipeline
    pass
elif info["total_tables"] > 0:
    # Route to table extraction
    pass
elif info["total_form_fields"] > 0:
    # Route to form extraction
    pass
else:
    # Standard text extraction
    pass
```

## Related

- [Batch Processing](batch-processing.md) for auditing entire collections
- [LLM Ingestion](llm-ingestion.md) for token budget estimation
- [CLI Reference](../cli-reference.md) for detect mode flags
