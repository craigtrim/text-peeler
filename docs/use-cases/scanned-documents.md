# Use Case: Scanned Documents

OCR scanned and image-only PDFs with smart per-page text density checks.

## The Problem

Scanned PDFs contain images of pages, not selectable text. Standard text extraction returns nothing. OCR is required, but blindly running OCR on every page of a mixed document wastes time and produces duplicate text for pages that already have a digital text layer.

## The Solution

Text Peeler provides three modes for handling scanned content:

- **`scanned`**: Full OCR on every page (for documents you know are fully scanned)
- **`mixed`**: Per-page text density routing (OCR only the pages that need it)
- **`detect`**: Classify the document first so you know which mode to use

## Workflow

### Fully scanned documents

When you know the entire document is scanned:

```bash
text-peeler-scanned contract.pdf
```

Every page is rendered to an image and processed through Tesseract. Text output is delivered page by page.

### Mixed documents

When a PDF has some digital pages and some scanned pages:

```bash
text-peeler-mixed annual-report.pdf
```

Each page is checked for text density. Pages with sufficient selectable text use native extraction (fast). Pages below the threshold are sent to OCR (slower, but necessary). The output is seamless: you get text from every page regardless of how it was stored.

### Check first, then extract

```bash
text-peeler-detect mystery.pdf
```

```
Type: mixed
Pages: 50 (42 text, 8 scanned)
Images: 15  Tables: 4  Form fields: 0
Auto extractor: mixed
Recommended: mixed, tables, images
```

Now you know 8 of 50 pages need OCR. Use `mixed` mode:

```bash
text-peeler-mixed mystery.pdf --format json > extracted.json
```

## Memory Safety

Scanned PDFs can be large. A 200-page document at 300 DPI produces substantial image data. Text Peeler renders pages one at a time, never loading the entire document into memory. This prevents OOM errors on large scanned archives.

## Improving OCR Quality

### Preprocessing with ocrmypdf

For documents with heavy skew, noise, or poor scan quality:

```bash
ocrmypdf --deskew --clean input.pdf cleaned.pdf
text-peeler-scanned cleaned.pdf
```

The `--deskew` flag straightens rotated pages. The `--clean` flag removes background noise. Both improve Tesseract accuracy.

### DPI considerations

Tesseract performs best at 300 DPI. If your scanned PDFs were created at lower resolution, OCR accuracy will suffer. There is no way to recover information that was not captured during scanning, but preprocessing can help maximize what is there.

### Language support

Tesseract supports many languages. If your documents are not in English, install the appropriate language pack:

```bash
# macOS
brew install tesseract-lang

# Debian/Ubuntu
apt install tesseract-ocr-deu  # German
apt install tesseract-ocr-fra  # French
apt install tesseract-ocr-jpn  # Japanese
```

## Output Formats

All three modes (scanned, mixed, native) produce the same output structure:

**Plain text:**
```
--- Page 1 ---
OCR'd content from page one.

--- Page 2 ---
OCR'd content from page two.
```

**JSON:**
```json
[
  {"page": 1, "text": "OCR'd content from page one."},
  {"page": 2, "text": "OCR'd content from page two."}
]
```

**Markdown:**
```markdown
## Page 1

OCR'd content from page one.

## Page 2

OCR'd content from page two.
```

## Performance Expectations

OCR is inherently slower than native text extraction. Rough guidance:

| Document type | Speed |
|---------------|-------|
| Digital (native) | Fast, nearly instant |
| Scanned (OCR) | A few seconds per page |
| Mixed (hybrid) | Fast for digital pages, OCR speed for scanned pages |

For large batches of scanned documents, see [Batch Processing](batch-processing.md) for parallel execution strategies.

## Related

- [Batch Processing](batch-processing.md) for processing many scanned PDFs
- [Document Auditing](document-auditing.md) for classifying documents before extraction
- [Installation](../installation.md) for Tesseract setup
