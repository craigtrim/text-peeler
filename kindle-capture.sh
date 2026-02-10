#!/usr/bin/env bash
# Capture each page of an open Kindle book as a JPG screenshot.
# Usage: ./kindle-capture.sh <num_pages> [output_dir]
#
# Prerequisites:
#   - Kindle app must be open with the book you want to capture
#   - Grant your terminal app (Terminal.app or iTerm2) accessibility permissions:
#     System Settings > Privacy & Security > Accessibility

set -euo pipefail

# --- colors ---
if [ -t 1 ]; then
    BOLD="\033[1m" DIM="\033[2m" RED="\033[31m"
    GREEN="\033[32m" CYAN="\033[36m" YELLOW="\033[33m" RESET="\033[0m"
else
    BOLD="" DIM="" RED="" GREEN="" CYAN="" YELLOW="" RESET=""
fi

info()  { printf "${BOLD}${CYAN}[INFO]${RESET}  %s\n" "$*"; }
ok()    { printf "${BOLD}${GREEN}[ OK ]${RESET}  %s\n" "$*"; }
die()   { printf "\n${BOLD}${RED}[FAIL]${RESET}  %s\n" "$*"; exit 1; }

# --- resolve project root & activate its venv ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_BIN="$(cd "$SCRIPT_DIR" && poetry env info --executable 2>/dev/null)" \
    || die "Cannot resolve poetry venv. Run 'make all' in $SCRIPT_DIR first."
VENV_DIR="$(dirname "$(dirname "$VENV_BIN")")"
export PATH="$VENV_DIR/bin:$PATH"

# --- args ---
pages="${1:-}"
outdir="${2:-./kindle-pages}"

[ -n "$pages" ] || die "usage: $0 <num_pages> [output_dir]"
[[ "$pages" =~ ^[0-9]+$ ]] || die "num_pages must be a positive integer"
[ "$pages" -gt 0 ] || die "num_pages must be > 0"

mkdir -p "$outdir"
outdir="$(cd "$outdir" && pwd)"

# --- find Kindle PID ---
kindle_pid=$(pgrep -ix "Amazon Kindle" 2>/dev/null || pgrep -if "Amazon Kindle" 2>/dev/null | head -1) \
    || die "Kindle process not found. Is the Amazon Kindle app running?"

# --- find Kindle CGWindowID via pyobjc-framework-Quartz ---
kindle_wid=$(python3 -c "
import Quartz, sys
wl = Quartz.CGWindowListCopyWindowInfo(Quartz.kCGWindowListOptionOnScreenOnly, Quartz.kCGNullWindowID)
for w in wl:
    if w.get('kCGWindowOwnerPID') == $kindle_pid and w.get('kCGWindowLayer', -1) == 0:
        print(w['kCGWindowNumber'])
        sys.exit(0)
sys.exit(1)
") || die "Cannot find Kindle window. Is a book open and visible?"

# --- banner ---
printf "\n${BOLD}kindle-capture${RESET} ${DIM}· text-peeler${RESET}\n"
printf "${DIM}pages: %d  output: %s${RESET}\n" "$pages" "$outdir"
printf "${DIM}pid: %s  window id: %s${RESET}\n\n" "$kindle_pid" "$kindle_wid"

# --- bring Kindle to front ---
osascript -e 'tell application "Amazon Kindle" to activate' 2>/dev/null || true
sleep 1

# --- capture loop ---
captured=0
for ((i = 1; i <= pages; i++)); do
    fname=$(printf "page-%04d.jpg" "$i")
    fpath="$outdir/$fname"

    info "page $i / $pages"

    screencapture -l "$kindle_wid" -t jpg -x "$fpath"

    if [ -f "$fpath" ]; then
        ok "$fname"
        captured=$((captured + 1))
    else
        die "screencapture failed on page $i"
    fi

    # send right-arrow to turn page (unless last page)
    if [ "$i" -lt "$pages" ]; then
        osascript -e 'tell application "System Events" to tell process "Amazon Kindle" to key code 124'
        sleep 0.8
    fi
done

# --- summary ---
printf "\n${BOLD}────────────────────────────────${RESET}\n"
printf "${GREEN}captured${RESET} %d pages  " "$captured"
printf "${DIM}-> %s${RESET}\n\n" "$outdir"
