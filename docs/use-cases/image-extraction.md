# Use Case: Image Extraction

Recover embedded images with page context and metadata.

## The Problem

PDFs often contain charts, diagrams, photographs, and figures that carry critical information. Standard text extraction ignores them completely. Manual screenshotting is tedious and loses metadata.

## The Solution

Text Peeler's `images` mode uses pymupdf to enumerate every embedded image in the document, extract its metadata (dimensions, colorspace), and capture the surrounding text for context.

## Workflow

### Basic image extraction

```bash
text-peeler-images report.pdf
```

Outputs JSON with image metadata and surrounding text.

### Save as Markdown

```bash
text-peeler-images report.pdf --format md > images.md
```

### Detect images first

```bash
text-peeler-detect report.pdf --json | python3 -c "import sys,json; d=json.load(sys.stdin); print(f'Images: {d[\"total_images\"]}')"
```

## JSON Output Structure

```json
[
  {
    "page": 1,
    "image_index": 0,
    "width": 1200,
    "height": 800,
    "colorspace": "RGB",
    "surrounding_text": "Figure 1: Quarterly revenue by region"
  },
  {
    "page": 3,
    "image_index": 0,
    "width": 640,
    "height": 480,
    "colorspace": "Gray",
    "surrounding_text": "Appendix A: Original scan of signed agreement"
  }
]
```

Each image entry includes:
- Page number and index (for pages with multiple images)
- Pixel dimensions
- Colorspace (RGB, CMYK, Gray)
- Nearby text that often serves as a caption or reference

## Working with Image Metadata in Python

```python
import json

with open("images.json") as f:
    images = json.load(f)

# Find all large images (likely charts or full-page scans)
large = [img for img in images if img["width"] > 800 and img["height"] > 600]

# Find images with captions containing specific keywords
charts = [img for img in images if "revenue" in img["surrounding_text"].lower()]
```

## Combining Images with Other Content

Ensemble mode extracts images alongside text and tables:

```bash
text-peeler-ensemble report.pdf results.json
```

The images section in the ensemble output lets you cross-reference image locations with the text content on the same pages.

## Use with Vision LLMs

Image metadata from Text Peeler pairs well with multimodal LLMs:

1. Extract image metadata to identify which images matter
2. Use the surrounding text as context for image analysis
3. Pass the image data and context to a vision model for interpretation

```python
import json

with open("images.json") as f:
    images = json.load(f)

for img in images:
    prompt = f"This image appears on page {img['page']}. "
    prompt += f"Nearby text says: '{img['surrounding_text']}'. "
    prompt += "Describe what this image shows."
    # Send prompt + image to your vision model
```

## Batch Image Inventory

Survey images across an entire document collection:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  count=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['total_images'])")
  echo "$(basename "$pdf"): $count images"
done
```

## Related

- [LLM Ingestion](llm-ingestion.md) for feeding image context into language models
- [Batch Processing](batch-processing.md) for processing many documents
- [Output Formats](../output-formats.md) for JSON schema details
