# Output Formats

Every extractor supports multiple output formats. This guide documents the structure of each format so you can integrate Text Peeler into your own pipelines.

## Format Support Matrix

| Extractor | Default | txt | json | md | csv |
|-----------|---------|-----|------|----|-----|
| native | txt | Y | Y | Y | |
| scanned | txt | Y | Y | Y | |
| mixed | txt | Y | Y | Y | |
| tables | json | Y | Y | Y | Y |
| images | json | Y | Y | Y | |
| forms | json | Y | Y | Y | Y |

## Plain Text (`txt`)

Page-delimited output with markers:

```
--- Page 1 ---
Content of page one goes here.

--- Page 2 ---
Content of page two goes here.
```

Best for piping to other tools, grep, or simple ingestion.

## JSON (`json`)

### Text Extractors (native, scanned, mixed)

Array of page objects:

```json
[
  {
    "page": 1,
    "text": "Content of page one."
  },
  {
    "page": 2,
    "text": "Content of page two."
  }
]
```

### Table Extractor

Array of table objects with page numbers and row data:

```json
[
  {
    "page": 3,
    "table_index": 0,
    "headers": ["Name", "Amount", "Date"],
    "rows": [
      ["Alice", "100", "2024-01-15"],
      ["Bob", "250", "2024-01-16"]
    ]
  }
]
```

### Image Extractor

Array of image metadata objects:

```json
[
  {
    "page": 1,
    "image_index": 0,
    "width": 640,
    "height": 480,
    "colorspace": "RGB",
    "surrounding_text": "Figure 1: System overview"
  }
]
```

### Form Extractor

Array of form field objects:

```json
[
  {
    "page": 1,
    "field_name": "full_name",
    "field_type": "Text",
    "value": "Jane Doe"
  }
]
```

### Ensemble Output

Merged JSON containing analysis metadata and each extractor's results:

```json
{
  "analysis": {
    "pdf_path": "report.pdf",
    "page_count": 24,
    "pdf_type": "mixed",
    "auto_extractor": "mixed",
    "recommended_extractors": ["mixed", "tables", "images"]
  },
  "extractors": {
    "mixed": [ ... ],
    "tables": [ ... ],
    "images": [ ... ]
  }
}
```

## Markdown (`md`)

Page-delimited with H2 headers:

```markdown
## Page 1

Content of page one.

## Page 2

Content of page two.
```

Good for rendering in documentation systems or feeding into Markdown-aware LLMs.

## CSV (`csv`)

Available for `tables` and `forms` extractors only.

### Tables CSV

First row is the header, followed by data rows:

```csv
Name,Amount,Date
Alice,100,2024-01-15
Bob,250,2024-01-16
```

### Forms CSV

```csv
page,field_name,field_type,value
1,full_name,Text,Jane Doe
1,email,Text,jane@example.com
2,agree_terms,CheckBox,Yes
```

## Choosing a Format

| Goal | Recommended Format |
|------|--------------------|
| Pipe to another CLI tool | txt |
| Load into Python/JS for processing | json |
| Feed into an LLM | md or json |
| Import into a spreadsheet | csv |
| Generate documentation | md |
| Archive extraction results | json |
