# Use Case: Form Extraction

Extract fillable form fields with type-aware parsing.

## The Problem

PDF forms (tax documents, applications, surveys) contain fillable fields with typed data: text inputs, checkboxes, dropdowns, date pickers. The field names and values are embedded in the PDF's widget layer, invisible to standard text extraction.

## The Solution

Text Peeler's `forms` mode uses pymupdf to iterate over form widgets on each page, extracting field names, types, and current values.

## Workflow

### Basic form extraction

```bash
text-peeler-forms tax-form.pdf
```

Outputs JSON by default with field names, types, and values.

### Export as CSV

```bash
text-peeler-forms application.pdf --format csv > fields.csv
```

Useful for importing form data into a database or spreadsheet.

### Detect forms before extracting

```bash
text-peeler-detect application.pdf
```

```
Type: digital
Pages: 4 (4 text, 0 scanned)
Images: 0  Tables: 0  Form fields: 23
Auto extractor: native
Recommended: native, forms
```

If `total_form_fields` is 0, the PDF does not contain fillable fields.

## JSON Output Structure

```json
[
  {
    "page": 1,
    "field_name": "full_name",
    "field_type": "Text",
    "value": "Jane Doe"
  },
  {
    "page": 1,
    "field_name": "date_of_birth",
    "field_type": "Text",
    "value": "1990-03-15"
  },
  {
    "page": 2,
    "field_name": "agree_terms",
    "field_type": "CheckBox",
    "value": "Yes"
  },
  {
    "page": 2,
    "field_name": "state",
    "field_type": "ComboBox",
    "value": "California"
  }
]
```

## Field Types

| Type | Description |
|------|-------------|
| Text | Free text input |
| CheckBox | Boolean toggle |
| ComboBox | Dropdown selection |
| ListBox | Multi-select list |
| RadioButton | Mutually exclusive option group |

## Working with Form Data in Python

```python
import json

with open("form-data.json") as f:
    fields = json.load(f)

# Build a key-value dict from form fields
form_data = {f["field_name"]: f["value"] for f in fields}

print(form_data["full_name"])      # Jane Doe
print(form_data["agree_terms"])    # Yes
```

### Validating completeness

```python
# Find empty required fields
empty = [f for f in fields if not f["value"]]
if empty:
    print("Missing fields:")
    for f in empty:
        print(f"  - {f['field_name']} (page {f['page']})")
```

## Combining Forms with Text

Use ensemble mode to get both the form field data and the surrounding text:

```bash
text-peeler-ensemble application.pdf results.json
```

This is useful when you need both the printed instructions and the filled-in values.

## Batch Form Processing

Process a folder of completed forms:

```bash
for pdf in /path/to/forms/*.pdf; do
  text-peeler-forms "$pdf" --format csv >> all-forms.csv
done
```

Or with separate output files:

```bash
for pdf in /path/to/forms/*.pdf; do
  outfile="/path/to/output/$(basename "$pdf" .pdf).json"
  text-peeler-forms "$pdf" "$outfile"
done
```

## Limitations

- Only fillable (AcroForm/widget) fields are extracted. If a form was created as a flat PDF with text positioned to look like fields, those are not form fields and will not appear.
- Scanned paper forms need OCR, not form extraction. Use `scanned` or `mixed` mode for those.
- Digital signatures are not extracted as form fields.

## Related

- [Output Formats](../output-formats.md) for CSV and JSON schema details
- [Batch Processing](batch-processing.md) for processing many forms at once
- [Document Auditing](document-auditing.md) for detecting form fields before extracting
