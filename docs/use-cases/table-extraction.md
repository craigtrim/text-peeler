# Use Case: Table Extraction

Pull tabular data out of PDFs as CSV or JSON without manual copy-paste.

## The Problem

Tables in PDFs look structured to humans but are stored as positioned text fragments. Selecting and copying a table from a PDF usually produces garbled rows and misaligned columns. Getting clean tabular data requires specialized geometry-aware extraction.

## The Solution

Text Peeler's `tables` mode uses pdfplumber to detect table boundaries, identify columns and rows, and extract structured data with headers preserved.

## Workflow

### Basic table extraction

```bash
text-peeler-tables report.pdf
```

Outputs JSON by default with page numbers, headers, and row data.

### Export as CSV

```bash
text-peeler-tables report.pdf --format csv > tables.csv
```

Ideal for importing into Excel, Google Sheets, or pandas.

### Save to a file

```bash
text-peeler-tables report.pdf output.json --format json
```

## JSON Output Structure

```json
[
  {
    "page": 3,
    "table_index": 0,
    "headers": ["Product", "Q1", "Q2", "Q3", "Q4"],
    "rows": [
      ["Widget A", "1200", "1350", "1100", "1500"],
      ["Widget B", "800", "950", "1050", "1100"]
    ]
  },
  {
    "page": 5,
    "table_index": 0,
    "headers": ["Region", "Revenue", "Growth"],
    "rows": [
      ["North", "$2.4M", "12%"],
      ["South", "$1.8M", "8%"]
    ]
  }
]
```

Each table includes:
- The page number where it was found
- A table index (for pages with multiple tables)
- Extracted headers (first row)
- All data rows

## Working with Extracted Tables in Python

```python
import json

with open("tables.json") as f:
    tables = json.load(f)

for table in tables:
    print(f"Page {table['page']}: {len(table['rows'])} rows")
    print(f"Columns: {table['headers']}")
```

### Loading into pandas

```python
import json
import pandas as pd

with open("tables.json") as f:
    tables = json.load(f)

# Convert each table to a DataFrame
frames = []
for table in tables:
    df = pd.DataFrame(table["rows"], columns=table["headers"])
    df["_page"] = table["page"]
    frames.append(df)

# Combine all tables
combined = pd.concat(frames, ignore_index=True)
```

## Combining Tables with Text

Use ensemble mode to extract both text and tables:

```bash
text-peeler-ensemble report.pdf results.json
```

The ensemble output includes both the text extractor's results and the table extractor's results. This lets you correlate table data with surrounding narrative text.

## When Tables Are Not Detected

pdfplumber detects tables based on visual cues: ruled lines, cell boundaries, and aligned text columns. Some PDFs use spacing instead of lines to create the appearance of a table. These "borderless tables" are harder to detect.

If tables are not being found:

1. Open the PDF and check whether the table has visible cell borders
2. Try extracting the page as text and look for tab-separated or space-aligned data
3. For borderless tables, consider extracting the full page text and parsing it with your own logic

## Large Tables Spanning Multiple Pages

When a table spans multiple pages, each page's portion is extracted as a separate table object. You will need to merge them in post-processing:

```python
# Tables from consecutive pages with the same headers are likely continuations
current = None
merged = []

for table in tables:
    if current and table["headers"] == current["headers"]:
        current["rows"].extend(table["rows"])
    else:
        if current:
            merged.append(current)
        current = table.copy()

if current:
    merged.append(current)
```

## Related

- [Output Formats](../output-formats.md) for CSV layout details
- [LLM Ingestion](llm-ingestion.md) for feeding table data into language models
- [Batch Processing](batch-processing.md) for extracting tables from many PDFs
