#!/usr/bin/env bash
# g1pb-card (2026-12-26): GoW1 PC card run for the update_g1pb1 checks (docs/frozen-source-audit.md "PC checks").
# Loads save slot 1 of a COPY of a card, optionally saves at the altar it starts on, optionally kills the run in the
# middle of the card write. Hidden desktop (gowdesk) + outside watcher ("visible 0"), silent, under GoW II's PC lock.
# usage: cardrun.sh <bin dir under port/g1pb> <out dir under port/g1pb, e.g. card/<name>> <card file> <secs> <mode>
#   (env SKIP_FMV=0 plays the movies, CAPS=<capture list> overrides the shots, XENV="K=V ..." adds diagnostic env)
#   mode: load  = title -> Load -> slot 1, no save
#         save  = load + savetest.py's save keys (R2 at the altar, X through the menus)
#         kill<ms> = save, and kill the run <ms> ms after the card file first changes (crash / power cut in the write)
# The card is copied to <out>/card.ps2 first (the source is never written); <out> is wiped.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
X=$ROOT/port/g1pb/$1; O=$ROOT/port/g1pb/$2; SRC=$3; S=$4; MODE=$5
[ -f "$X/ps2EntryRunner.exe" ] && [ -f "$SRC" ] || { echo "usage: cardrun.sh <bin> <out> <card> <secs> <mode>"; exit 2; }
ram=$(powershell -NoProfile -c "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB)" | tr -d "\r")
[ "$ram" -lt 6 ] && { echo "free RAM ${ram} GB < 6, stop"; exit 1; }
rm -rf "$O"; mkdir -p "$O"; cp "$SRC" "$O/card.ps2"; md5sum "$O/card.ps2" | cut -c1-32 > "$O/card.in.md5"
rm -f "$X"/gow_pad_test_*.ppm
KEYS='5:start,16:abajo,24:x,89:x'
[ "$MODE" != load ] && KEYS="$KEYS,g4:r2,g7:x,g9:x,g11:arriba,g12.5:x,g20:x,g22:x"
[[ "$MODE" == keys=* ]] && KEYS=${MODE#keys=}   # keys=<pad script>: any route (e.g. New Game with SKIP_FMV=0)
source "$ROOT/../God Of War II/port/hw/pc_lock.sh"; source "$ROOT/../God Of War II/port/hw/pc_window_env.sh"
pc_lock_wait "g1pb-card (gow1 PC card run $1 $2)" 14400 || exit 9; trap pc_lock_release EXIT
pc_window_setup "$X" || exit 1
pc_window_watch_start "$O/watch.log" $((S + 120))
cd "$X"
env GOW_AUDIO_OUT=0 GOW_AUDIO=0 GOW_PC_NOPAD=1 PS2X_GS_WORKER=1 GOW_GS_FINISH_ASINCRONO=1 GOW_SKIP_FMV=${SKIP_FMV:-1} GOW_PAD_TEST=1 \
  GOW_PERF_DIAG=1 GOW_PERF_FRAME_PC=0x001837B8 GOW_FAST_BOOT=1 GOW_DELTA_DIAG=1 $WENV ${XENV:-} \
  GOW_MC0="$(cygpath -w "$O/card.ps2")" GOW_PAD_GUION="$KEYS" GOW_PAD_CAPTURAS="${CAPS:-g2,g6,g10,g14,g18,g22,g26,g30}" \
  "$GOWDESK" run "$PC_DESKTOP" "$(cygpath -w "$X/ps2EntryRunner.exe")" "$(cygpath -w "$ROOT/disc-usa/SCUS_973.99")" \
  > "$O/log.txt" 2>&1 &
pid=$!; t0=$(date +%s)
killrun() { # only the runner started from this bin dir (and its gowdesk parent: the job object ends with it)
  powershell -NoProfile -c "Get-CimInstance Win32_Process | Where-Object { \$_.ExecutablePath -like '*\\port\\g1pb\\$1\\ps2EntryRunner.exe' } | ForEach-Object { taskkill /PID \$_.ProcessId /T /F }" >/dev/null 2>&1
}
if [[ "$MODE" == kill* ]]; then
  ms=${MODE#kill}; m0=$(date -r "$O/card.ps2" +%s%N); wp=; tw=0
  while [ $(( $(date +%s) - t0 )) -lt "$S" ] && kill -0 $pid 2>/dev/null; do
    if [ -z "$wp" ] && [ $(( $(date +%s) - tw )) -ge 3 ]; then  # the runner's Windows PID, for a fast kill
      tw=$(date +%s); wp=$(powershell -NoProfile -c "Get-CimInstance Win32_Process | Where-Object { \$_.ExecutablePath -like '*\\port\\g1pb\\$1\\ps2EntryRunner.exe' } | ForEach-Object { \$_.ProcessId }" | tr -d '\r' | head -1)
    fi
    if [ "$(date -r "$O/card.ps2" +%s%N)" != "$m0" ] || [ -f "$O/card.ps2.bak" ] || [ -f "$O/card.ps2.bak.tmp" ]; then
      t1=$(date +%s%N); sleep "$(awk "BEGIN{print $ms/1000}")"; if [ -n "$wp" ]; then taskkill //PID "$wp" //F >/dev/null 2>&1; else killrun "$1"; fi
      echo "killed $(( ($(date +%s%N) - t1) / 1000000 )) ms after the first card change" | tee "$O/kill.txt"; break
    fi
    sleep 0.02
  done
else
  while [ $(( $(date +%s) - t0 )) -lt "$S" ] && kill -0 $pid 2>/dev/null; do sleep 1; done
fi
killrun "$1"; wait $pid 2>/dev/null
pc_window_watch_stop "$O/watch.log" && echo "WATCH visible 0" || echo "WATCH: a window was visible"
for f in gow_pad_test_*.ppm; do [ -f "$f" ] && python -I "$ROOT/tools/ppm2png.py" "$f" "$O/${f%.ppm}.png" && rm -f "$f"; done
cd "$ROOT"; grep -a -E "gameplay start|\[SIO2\]|rt-mem\] (inv|ERR)|exhausted" "$O/log.txt" | head -20
ls -la "$O" | grep -E "card|kill"; python -I port/g1pb/cardcheck.py "$O/card.ps2" "$SRC"; echo CARDRUN_DONE
