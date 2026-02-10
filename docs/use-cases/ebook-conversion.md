# Use Case: Ebook Conversion

Chapter-level text extraction from EPUB and legacy ebook formats.

## The Problem

Ebooks come in many formats: EPUB, MOBI, LIT, PRC. Each format has its own structure and encoding. Extracting clean text while preserving chapter boundaries requires format-specific handling.

## The Solution

Text Peeler provides two ebook extractors:

- **`epub`**: Native EPUB parsing with ebooklib. Extracts chapter-level text with HTML cleanup.
- **`ebook`**: Legacy format support (.mobi, .lit, .prc) via Calibre's ebook-convert. Converts to EPUB first, then extracts.

## Workflow

### EPUB files

```bash
text-peeler-epub novel.epub
```

Outputs chapter text, one chapter per section. The HTML content is stripped down to clean text using BeautifulSoup.

### Legacy ebook formats

```bash
text-peeler-ebook book.mobi
text-peeler-ebook document.lit
text-peeler-ebook manual.prc
```

Requires [Calibre](https://calibre-ebook.com/) to be installed. The file is first converted to EPUB, then extracted.

### Choose your format

```bash
# Plain text (default)
text-peeler-epub novel.epub --format txt

# JSON with chapter structure
text-peeler-epub novel.epub --format json

# Markdown with chapter headers
text-peeler-epub novel.epub --format md
```

## JSON Output Structure

```json
[
  {
    "page": 1,
    "text": "Chapter 1\n\nIt was a bright cold day in April..."
  },
  {
    "page": 2,
    "text": "Chapter 2\n\nWinston Smith walked through the glass doors..."
  }
]
```

Note: For ebooks, "page" corresponds to chapter index, not a physical page number.

## Working with Chapters in Python

```python
import json

with open("chapters.json") as f:
    chapters = json.load(f)

print(f"Total chapters: {len(chapters)}")

for ch in chapters:
    preview = ch["text"][:100]
    print(f"Chapter {ch['page']}: {preview}...")
```

### Word count per chapter

```python
for ch in chapters:
    words = len(ch["text"].split())
    print(f"Chapter {ch['page']}: {words:,} words")
```

## Detection

The detect command recognizes EPUB files:

```bash
text-peeler-detect novel.epub
```

```
Type: epub
Pages: 24
Auto extractor: epub
Recommended: epub
```

## Batch Ebook Processing

Convert an entire library:

```bash
# All EPUBs
for epub in /path/to/books/*.epub; do
  outfile="/path/to/output/$(basename "$epub" .epub).json"
  text-peeler-epub "$epub" "$outfile" --format json
done

# All MOBIs (requires Calibre)
for mobi in /path/to/books/*.mobi; do
  outfile="/path/to/output/$(basename "$mobi" .mobi).json"
  text-peeler-ebook "$mobi" "$outfile" --format json
done
```

## Supported Formats

| Extension | Extractor | Requires |
|-----------|-----------|----------|
| `.epub` | epub | ebooklib (Python) |
| `.mobi` | ebook | Calibre |
| `.lit` | ebook | Calibre |
| `.prc` | ebook | Calibre |

## Related

- [Installation](../installation.md) for Calibre setup
- [LLM Ingestion](llm-ingestion.md) for feeding ebook text into language models
- [Batch Processing](batch-processing.md) for processing many ebooks
