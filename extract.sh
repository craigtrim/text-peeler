#!/bin/bash
# Master entry point for PDF extraction utilities.
# Usage: ./extract.sh <mode> <input.pdf> [output] [--format txt|json|md|csv]
# Modes: native, scanned, mixed, tables, images, forms, auto, ensemble, detect

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Colors ---
BOLD="\033[1m"
DIM="\033[2m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
RESET="\033[0m"

# --- Functions ---
info()    { printf "${CYAN}${BOLD}▸${RESET} %s\n" "$1"; }
success() { printf "${GREEN}${BOLD}✔${RESET} %s\n" "$1"; }
warn()    { printf "${YELLOW}${BOLD}⚠${RESET} %s\n" "$1"; }
error()   { printf "${RED}${BOLD}✖${RESET} %s\n" "$1"; }

run_python() {
  poetry -C "$SCRIPT_DIR" run python "$@"
}

# --- Usage ---
if [ $# -lt 2 ]; then
  echo ""
  printf "${BOLD}Usage:${RESET} %s <mode> <input.pdf> [output] [--format fmt]\n" "$0"
  echo ""
  printf "  ${BOLD}Modes:${RESET}\n"
  printf "    native     Extract text from digital PDFs\n"
  printf "    scanned    OCR scanned/image-only PDFs\n"
  printf "    mixed      Per-page native/OCR detection\n"
  printf "    tables     Extract tables (pdfplumber)\n"
  printf "    images     Extract images + surrounding text\n"
  printf "    forms      Extract form fields\n"
  printf "    auto       Detect PDF type, route to best extractor\n"
  printf "    ensemble   Run all relevant extractors, merge JSON\n"
  printf "    detect     Analyze PDF and recommend extractors\n"
  echo ""
  printf "  ${BOLD}Formats:${RESET} txt, json, md, csv (availability varies by mode)\n"
  echo ""
  printf "  ${DIM}Examples:${RESET}\n"
  printf "    %s native report.pdf\n" "$0"
  printf "    %s tables report.pdf output.csv --format csv\n" "$0"
  printf "    %s auto report.pdf\n" "$0"
  printf "    %s ensemble report.pdf results.json\n" "$0"
  echo ""
  exit 1
fi

MODE="$1"
PDF="$2"
shift 2

if [ ! -f "$PDF" ]; then
  error "File '${PDF}' not found."
  exit 1
fi

# --- Route ---
case "$MODE" in
  native)
    run_python "$SCRIPT_DIR/extractors/native.py" "$PDF" "$@"
    ;;
  scanned)
    run_python "$SCRIPT_DIR/extractors/scanned.py" "$PDF" "$@"
    ;;
  mixed)
    run_python "$SCRIPT_DIR/extractors/mixed.py" "$PDF" "$@"
    ;;
  tables)
    run_python "$SCRIPT_DIR/extractors/tables.py" "$PDF" "$@"
    ;;
  images)
    run_python "$SCRIPT_DIR/extractors/images.py" "$PDF" "$@"
    ;;
  forms)
    run_python "$SCRIPT_DIR/extractors/forms.py" "$PDF" "$@"
    ;;
  detect)
    run_python "$SCRIPT_DIR/detect.py" "$PDF" "$@"
    ;;
  auto)
    # Run detect to find the best extractor, then run it
    AUTO_MODE=$(run_python "$SCRIPT_DIR/detect.py" "$PDF" --json | python3 -c "import sys,json; print(json.load(sys.stdin)['auto_extractor'])")
    info "Detected mode: ${AUTO_MODE}"
    exec "$0" "$AUTO_MODE" "$PDF" "$@"
    ;;
  ensemble)
    run_python "$SCRIPT_DIR/ensemble.py" "$PDF" "$@"
    ;;
  *)
    error "Unknown mode '${MODE}'."
    error "Valid modes: native, scanned, mixed, tables, images, forms, auto, ensemble, detect"
    exit 1
    ;;
esac
