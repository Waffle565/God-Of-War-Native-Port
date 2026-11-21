#!/usr/bin/env bash
# WSL: like make_update.sh, but from any build's ELF into any output folder, so a test build does not replace the
# installed update's files in out/update (the console test loop keeps the best build there).
# usage: make_update_to.sh <ps2EntryRunner.elf> <output folder, e.g. out/update_test>
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH=/opt/devkitpro/tools/bin:$PATH
ELF=$1
OUT=$2
EXEFS="$OUT/atmosphere/contents/0100D0D0600A0000/exefs"
rm -rf "$OUT"
mkdir -p "$EXEFS"
elf2nso "$ELF" "$EXEFS/main"
npdmtool "$HERE/gow.json" "$EXEFS/main.npdm"
ls -la "$EXEFS"
