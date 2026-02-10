# Use Case: LLM Ingestion

Feed PDFs into language models as clean, structured text.

## The Problem

Large language models need text input, but PDFs are opaque binary containers. A single PDF might hold selectable text on some pages, scanned images on others, embedded tables, and form fields. Copying and pasting loses structure. Most extraction tools handle only one content type well.

## The Solution

Text Peeler extracts every content type from a PDF and delivers it in LLM-friendly formats: JSON for structured pipelines, Markdown for context-aware prompts.

## Workflow

### 1. Analyze the document

```bash
text-peeler-detect contract.pdf --json
```

```json
{
  "pdf_type": "mixed",
  "page_count": 45,
  "pages_with_text": 38,
  "pages_without_text": 7,
  "total_tables": 12,
  "total_form_fields": 0,
  "recommended_extractors": ["mixed", "tables"]
}
```

### 2. Extract text as Markdown

```bash
text-peeler-mixed contract.pdf --format md > contract.md
```

Markdown is a natural fit for LLM prompts. Each page becomes an H2 section, preserving document structure without adding noise.

### 3. Extract tables separately

```bash
text-peeler-tables contract.pdf --format json > tables.json
```

Tables often contain the most valuable structured data in a document. Extracting them as JSON lets you inject them into your prompt as formatted data rather than raw text.

### 4. Or run everything at once

```bash
text-peeler-ensemble contract.pdf results.json
```

The ensemble output is a single JSON file with analysis metadata, extracted text, and table data. Parse it in Python and build your prompt from the parts you need.

## Example: Building an LLM Prompt

```python
import json

with open("results.json") as f:
    data = json.load(f)

# Get the text content
pages = data["extractors"]["mixed"]
full_text = "\n\n".join(p["text"] for p in pages)

# Get table data if present
tables = data["extractors"].get("tables", [])

prompt = f"""Analyze this contract and summarize the key terms.

## Document Text

{full_text}

## Tables Found

{json.dumps(tables, indent=2)}
"""
```

## Tips

- **Use Markdown format for chat-based LLMs.** The page headers help the model reference specific sections.
- **Use JSON format for programmatic pipelines.** Parse the structured output and inject only the pages or tables you need.
- **Run ensemble mode for unknown documents.** It auto-detects the right extractors and gives you everything in one pass.
- **Pre-filter with detect mode.** If you are processing thousands of PDFs, run detection first to skip documents that do not match your criteria.

## Token Budget Considerations

Large PDFs can produce more text than your model's context window allows. Strategies:

- Extract only specific pages by post-processing the JSON output
- Use the detection metadata to estimate document size before extraction
- Split ensemble output by extractor type and process tables separately from body text
- Use the page-level structure in JSON output to implement chunking

## Related

- [Batch Processing](batch-processing.md) for processing many documents
- [Output Formats](../output-formats.md) for JSON schema details
