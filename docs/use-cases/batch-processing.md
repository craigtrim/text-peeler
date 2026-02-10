# Use Case: Batch Processing

Process hundreds or thousands of mixed PDFs in a single pass.

## The Problem

Real document collections are messy. A folder of "PDFs" might contain digital reports, scanned contracts, spreadsheet exports with tables, and fillable government forms. Processing each one requires knowing what it is first.

## The Solution

Text Peeler's `detect` mode classifies each document, and `auto` mode routes to the right extractor automatically. Combine this with `extract-all.sh` or a simple shell loop for batch processing.

## Workflow

### Quick batch with extract-all.sh

```bash
./extract-all.sh /path/to/pdfs /path/to/output
```

This processes every PDF in the input directory and writes results to the output directory.

### Custom batch with auto mode

```bash
for pdf in /path/to/pdfs/*.pdf; do
  ./extract.sh auto "$pdf" "/path/to/output/$(basename "$pdf" .pdf).txt"
done
```

The `auto` mode runs detection, picks the best extractor, and runs it. You do not need to know anything about the PDFs in advance.

### Batch detection (triage first)

Run detection on everything before committing to extraction:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  echo "=== $(basename "$pdf") ==="
  text-peeler-detect "$pdf"
  echo ""
done
```

This gives you a quick inventory of what you are dealing with:

```
=== quarterly-report.pdf ===
Type: digital
Pages: 12 (12 text, 0 scanned)
Images: 3  Tables: 8  Form fields: 0
Auto extractor: native
Recommended: native, tables, images

=== signed-contract.pdf ===
Type: scanned
Pages: 6 (0 text, 6 scanned)
Images: 0  Tables: 0  Form fields: 0
Auto extractor: scanned
Recommended: scanned
```

### Batch ensemble (maximum coverage)

When you need everything from every document:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  outfile="/path/to/output/$(basename "$pdf" .pdf).json"
  text-peeler-ensemble "$pdf" "$outfile"
done
```

Each output file is a self-contained JSON document with analysis metadata and all extractor results.

## Parallel Processing

For large collections, run extractions in parallel:

```bash
# Using GNU parallel
find /path/to/pdfs -name "*.pdf" | \
  parallel -j4 './extract.sh auto {} /path/to/output/{/.}.txt'
```

```bash
# Using xargs
find /path/to/pdfs -name "*.pdf" -print0 | \
  xargs -0 -P4 -I{} ./extract.sh auto {} /path/to/output/
```

The extractors are independent processes with no shared state, so parallel execution is safe.

## Organizing Results by Type

Use detection to sort documents before extraction:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  pdf_type=$(text-peeler-detect "$pdf" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['pdf_type'])")
  mkdir -p "/path/to/sorted/$pdf_type"
  cp "$pdf" "/path/to/sorted/$pdf_type/"
done
```

Then process each category with the appropriate extractor and format:

```bash
# Digital PDFs as Markdown
for pdf in /path/to/sorted/digital/*.pdf; do
  text-peeler-native "$pdf" --format md > "/path/to/output/$(basename "$pdf" .pdf).md"
done

# Scanned PDFs as plain text
for pdf in /path/to/sorted/scanned/*.pdf; do
  text-peeler-scanned "$pdf" --format txt > "/path/to/output/$(basename "$pdf" .pdf).txt"
done
```

## Error Handling

Some PDFs in a batch will be corrupted, password-protected, or otherwise unreadable. Wrap your loop with error handling:

```bash
for pdf in /path/to/pdfs/*.pdf; do
  outfile="/path/to/output/$(basename "$pdf" .pdf).json"
  if text-peeler-ensemble "$pdf" "$outfile" 2>/dev/null; then
    echo "OK: $(basename "$pdf")"
  else
    echo "FAIL: $(basename "$pdf")" >> /path/to/output/errors.log
  fi
done
```

## Related

- [LLM Ingestion](llm-ingestion.md) for feeding batch results into language models
- [Document Auditing](document-auditing.md) for analyzing documents without extracting
- [CLI Reference](../cli-reference.md) for all extraction flags
