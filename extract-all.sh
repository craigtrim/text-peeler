#!/usr/bin/env bash
# Extract text from all PDFs, EPUBs, and legacy ebooks in a directory.
# Usage: ./extract-all.sh /path/to/directory

set -euo pipefail

# --- colors (disabled when not a terminal) ---
if [ -t 1 ]; then
    BOLD="\033[1m"
    DIM="\033[2m"
    RED="\033[31m"
    GREEN="\033[32m"
    YELLOW="\033[33m"
    CYAN="\033[36m"
    RESET="\033[0m"
else
    BOLD="" DIM="" RED="" GREEN="" YELLOW="" CYAN="" RESET=""
fi

info()  { printf "${BOLD}${CYAN}[INFO]${RESET}  %s\n" "$*"; }
ok()    { printf "${BOLD}${GREEN}[ OK ]${RESET}  %s\n" "$*"; }
skip()  { printf "${DIM}${YELLOW}[SKIP]${RESET}  %s\n" "$*"; }
warn()  { printf "${BOLD}${RED}[WARN]${RESET}  %s\n" "$*"; }

die() {
    printf "\n${BOLD}${RED}[FAIL]${RESET}  %s\n" "$1"
    shift
    for line in "$@"; do
        printf "        %s\n" "$line"
    done
    exit 1
}

# --- resolve project root & activate its venv ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_BIN="$(cd "$SCRIPT_DIR" && poetry env info --executable 2>/dev/null)" \
    || die "Cannot resolve poetry venv. Run 'make all' in $SCRIPT_DIR first."
VENV_DIR="$(dirname "$(dirname "$VENV_BIN")")"
export PATH="$VENV_DIR/bin:$PATH"

# --- args ---
dir="${1:-}"
[ -n "$dir" ] || die "usage: $0 <directory>"
[ -d "$dir" ] || die "'$dir' is not a directory"
dir="$(cd "$dir" && pwd)"

# --- banner ---
printf "\n${BOLD}extract-all${RESET} ${DIM}· text-peeler${RESET}\n"
printf "${DIM}scanning %s${RESET}\n\n" "$dir"

# --- main loop (recursive) ---
extracted=0
skipped=0
failed=0

while IFS= read -r -d '' file; do
    base="${file%.*}"
    relpath="${file#"$dir"/}"
    out="${base}.txt"

    if [ -f "$out" ]; then
        skip "$relpath  (${out##*/} exists)"
        skipped=$((skipped + 1))
        continue
    fi

    ext="${file##*.}"
    ext_lower="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"

    case "$ext_lower" in
        pdf)                cmd="text-peeler-native" ;;
        epub)               cmd="text-peeler-epub" ;;
        lit|prc|mobi)       cmd="text-peeler-ebook" ;;
        *)                  continue ;;
    esac

    info "$relpath  ->  ${out##*/}"

    errlog=$(mktemp)
    if $cmd "$file" "$out" --format txt 2>"$errlog"; then
        ok "$relpath"
        extracted=$((extracted + 1))
        rm -f "$errlog"
    else
        rc=$?
        stderr=$(cat "$errlog")
        rm -f "$errlog"
        rm -f "$out"
        if echo "$stderr" | grep -q "DRMError\|DRM-protected"; then
            warn "$relpath  (DRM-protected, skipping)"
            failed=$((failed + 1))
            continue
        fi
        die "$relpath" \
            "command:  $cmd \"$file\" \"$out\" --format txt" \
            "exit code: $rc" \
            "${stderr:+stderr:    $stderr}"
    fi
done < <(find "$dir" -type f \( \
    -iname '*.pdf' -o -iname '*.epub' -o \
    -iname '*.lit' -o -iname '*.prc' -o -iname '*.mobi' \
\) -print0 | sort -z)

# --- summary ---
printf "\n${BOLD}────────────────────────────────${RESET}\n"
printf "${GREEN}extracted${RESET} %d  " "$extracted"
printf "${YELLOW}skipped${RESET} %d  " "$skipped"
printf "${RED}drm${RESET} %d\n\n" "$failed"
