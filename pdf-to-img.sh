#!/bin/bash
# Converts each page of a PDF into separate images.
# Usage: ./pdf-to-img.sh <input.pdf> [output_directory] [format]
# Supported formats: jpg (default), png, tiff
# Requires: poppler (install via: brew install poppler)

set -euo pipefail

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
step()    { printf "${DIM}  %-40s${RESET}" "$1"; }

# --- Usage ---
if [ $# -lt 1 ]; then
  echo ""
  printf "${BOLD}Usage:${RESET} %s <input.pdf> [output_directory] [format]\n" "$0"
  echo ""
  printf "  ${DIM}Formats:${RESET} jpg ${DIM}(default)${RESET}, png, tiff\n"
  echo ""
  printf "  ${DIM}Examples:${RESET}\n"
  printf "    %s report.pdf\n" "$0"
  printf "    %s report.pdf output-dir png\n" "$0"
  echo ""
  exit 1
fi

INPUT_PDF="$1"

if [ ! -f "$INPUT_PDF" ]; then
  error "File '${INPUT_PDF}' not found."
  exit 1
fi

BASENAME=$(basename "$INPUT_PDF" .pdf)
OUTPUT_DIR="${2:-${BASENAME}-pages}"
FORMAT="${3:-jpg}"

# --- Validate format ---
case "$FORMAT" in
  jpg|jpeg) FORMAT="jpg" ;;
  png)      FORMAT="png" ;;
  tiff)     FORMAT="tiff" ;;
  *)
    error "Unsupported format '${FORMAT}'. Use: jpg, png, tiff"
    exit 1
    ;;
esac

# --- Header ---
echo ""
printf "${BOLD}${CYAN}  PDF → %s Converter${RESET}\n" "$(echo "$FORMAT" | tr '[:lower:]' '[:upper:]')"
printf "${DIM}  ─────────────────────────────${RESET}\n"
echo ""

# --- Setup ---
step "Creating output directory..."
mkdir -p "$OUTPUT_DIR"
printf "${GREEN}done${RESET}\n"

# --- Build pdftoppm args ---
PDFTOPPM_ARGS=()
case "$FORMAT" in
  jpg)
    PDFTOPPM_ARGS+=(-jpeg -jpegopt quality=85)
    EXT="jpg"
    ;;
  png)
    PDFTOPPM_ARGS+=(-png)
    EXT="png"
    ;;
  tiff)
    PDFTOPPM_ARGS+=(-tiff)
    EXT="tif"
    ;;
esac
PDFTOPPM_ARGS+=(-r 300)

# --- Convert ---
step "Converting '${BASENAME}.pdf'..."
if pdftoppm "${PDFTOPPM_ARGS[@]}" "$INPUT_PDF" "$OUTPUT_DIR/$BASENAME" 2>/dev/null; then
  printf "${GREEN}done${RESET}\n"
else
  printf "${RED}failed${RESET}\n"
  error "Conversion failed. Is poppler installed? (brew install poppler)"
  exit 1
fi

# --- Summary ---
COUNT=$(ls "$OUTPUT_DIR"/*."$EXT" 2>/dev/null | wc -l | tr -d ' ')

echo ""
success "Extracted ${BOLD}${COUNT}${RESET}${GREEN} page(s)${RESET} to ${BOLD}${OUTPUT_DIR}/${RESET}"
echo ""
