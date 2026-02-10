# Quickstart

Get your first extraction running in under a minute.

## 1. Install

```bash
pip install text-peeler
```

## 2. Detect What You Have

Before extracting, find out what is inside your PDF:

```bash
text-peeler-detect report.pdf
```

Sample output:

```
Type: mixed
Pages: 24 (18 text, 6 scanned)
Images: 12  Tables: 3  Form fields: 0
Auto extractor: mixed
Recommended: mixed, tables, images
```

This tells you the document has both digital and scanned pages, plus tables and images.

## 3. Extract

### Simple text extraction

```bash
text-peeler-native report.pdf
```

Prints plain text to stdout, one page at a time.

### Save to a file

```bash
text-peeler-native report.pdf > output.txt
```

### Choose a format

```bash
text-peeler-native report.pdf --format json
text-peeler-native report.pdf --format md
```

### Extract tables

```bash
text-peeler-tables report.pdf --format csv
```

### Run everything at once

```bash
text-peeler-ensemble report.pdf
```

This auto-detects the best extractors, runs them all, and merges results into a single JSON document.

## 4. Shell Router

If you cloned the repo, you can also use the shell entry point:

```bash
./extract.sh native report.pdf
./extract.sh tables report.pdf output.csv --format csv
./extract.sh auto report.pdf
./extract.sh ensemble report.pdf results.json
```

The `auto` mode runs detection first, then routes to the best single extractor.

## Next Steps

- [CLI Reference](cli-reference.md) for every flag and option
- [Output Formats](output-formats.md) for JSON schemas and CSV layouts
- [Use Cases](use-cases/) for real-world workflow examples
