#!/usr/bin/env bash
# gow2-pcq3: zones.py slot 1's run by hand with captures at fixed wall-clock seconds (where does the Load stop?).
# usage: pcdiag.sh <bin dir under port/g1pb> <out dir> [secs]
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
X=$ROOT/port/g1pb/$1; O=$ROOT/port/g1pb/$2; S=${3:-130}; rm -rf "$O"; mkdir -p "$O"; cp ref/saves/Mcd002.ps2 "$O/Mcd001.ps2"
rm -f "$X"/gow_pad_test_*.ppm
source "$ROOT/../God Of War II/port/hw/pc_lock.sh"; pc_lock_wait "gow2-pcq3 (gow1 PC load diag $1)" 14400 || exit 9; trap pc_lock_release EXIT
cd "$X"
env GOW_AUDIO_OUT=0 GOW_PC_NOPAD=1 GOW_AUDIO=0 GOW_WINDOW_BACKGROUND=1 GOW_IRX_CENSUS=1 GOW_RTMEM_SCAN=40,225,900 \
  PS2X_GS_WORKER=1 GOW_GS_FINISH_ASINCRONO=1 GOW_SKIP_FMV=1 GOW_PAD_TEST=1 GOW_PERF_DIAG=1 GOW_PERF_FRAME_PC=0x001837B8 \
  GOW_FAST_BOOT=1 GOW_DELTA_DIAG=1 GOW_MC0="$(cygpath -w "$O/Mcd001.ps2")" \
  GOW_PAD_GUION="${GUION:-5:start,16:abajo,24:x,89:x,g8:ldown*3,g13:lright*3,g18:lup*3,g23:lleft*3}" \
  GOW_PAD_CAPTURAS="${CAPS:-4,10,15,20,26,35,50,70,85,95,110,125}" \
  ./ps2EntryRunner.exe "$(cygpath -w "$ROOT/disc-usa/SCUS_973.99")" > "$O/log.txt" 2>&1 &
pid=$!; sleep $S
powershell -NoProfile -c "Get-CimInstance Win32_Process | Where-Object { \$_.ExecutablePath -like '*\\port\\g1pb\\$1\\ps2EntryRunner.exe' } | ForEach-Object { taskkill /PID \$_.ProcessId /T /F }" >/dev/null 2>&1
wait $pid 2>/dev/null
for f in gow_pad_test_*.ppm; do [ -f "$f" ] && python -I "$ROOT/tools/ppm2png.py" "$f" "$O/${f%.ppm}.png" && rm -f "$f"; done
ls "$O"; grep -a "gameplay start" "$O/log.txt"; echo DIAG_DONE
