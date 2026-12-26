#!/usr/bin/env bash
# g1-texslots (2026-12-26): the console long run g1l_s4 (reloads into save slot 2, ATHN03A) repeated on the PC oracle,
# to see whether GOW_GS_HW_TEXPARK_MB bounds the GS park cache ([gs-hw-cpu] parked=). docs/fair-readiness.md section 4.
# Exe port/g1pb/bin (g1pb1 PC, md5 fb7f4891): its park / evict code equals dips40s' (e91084c gs_hw_backend.cpp).
# Hidden desktop (gowdesk) + outside watcher ("visible 0"), silent, GoW II's PC lock, free RAM >= 6 GB checked.
# env BIN=<dir under port/g1pb> (default bin; a copy such as bin_t2 lets two runs go at once: own captures, own kill)
# env XENV="K=V ..." adds diagnostic env to the run (no spaces inside values)
# usage: pc_reload.sh <out dir under port/g1long/pc> <reloads> <period s> [park MB, empty = default 48]
#   The card is a COPY of the user's card (read-only source, md5 a69bacfb); the copy is deleted at the end.
#   Load of slot 2 from the title, then every <period> s of gameplay: select -> quit -> yes -> title -> Load -> slot 2.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
X=$ROOT/port/g1pb/${BIN:-bin}; O=$ROOT/port/g1long/pc/$1; N=$2; P=$3; MB=${4:-}
SRC=${CARD:-$ROOT/port/g1long/g1l_s4/claude_before.mcd}
[ -f "$X/ps2EntryRunner.exe" ] && [ -f "$SRC" ] && [ -n "$N" ] && [ -n "$P" ] || { echo "usage: pc_reload.sh <out> <reloads> <period> [mb]"; exit 2; }
ram=$(powershell -NoProfile -c "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB)" | tr -d "\r")
[ "$ram" -lt 6 ] && { echo "free RAM ${ram} GB < 6, stop"; exit 1; }
rm -rf "$O"; mkdir -p "$O"; cp "$SRC" "$O/card.ps2"
# initial load (wall seconds, as port/g1pb/cardrun.sh, + derecha = slot 2), then the reloads (gameplay seconds)
KEYS='5:start,16:abajo,24:x,85:derecha*0.3,89:x,95:x'
CAPS=${CAPS:-30,60,84,88,92,100}
for k in $(seq 1 "$N"); do
  r=$((k * P))
  KEYS="$KEYS,g$r:select*0.3,g$((r+2)):abajo*0.3,g$((r+3)):abajo*0.3,g$((r+4)):abajo*0.3,g$((r+5)):x*0.3"
  KEYS="$KEYS,g$((r+7)):arriba*0.3,g$((r+8)):x*0.3,g$((r+20)):abajo*0.3,g$((r+22)):x*0.3,g$((r+26)):derecha*0.3"
  KEYS="$KEYS,g$((r+28)):x*0.3,g$((r+31)):x*0.3,g$((r+34)):x*0.3"
  [ "$k" = 1 ] && CAPS="$CAPS,g$((r+1)),g$((r+6)),g$((r+9)),g$((r+19)),g$((r+21)),g$((r+25)),g$((r+27)),g$((r+30)),g$((r+33)),g$((r+45)),g$((r+60))"
done
S=$(( 110 + (N + 1) * P + 60 ))
echo "$KEYS" > "$O/keys.txt"; echo "park_mb=${MB:-default} reloads=$N period=$P secs=$S" > "$O/params.txt"
source "$ROOT/../God Of War II/port/hw/pc_lock.sh"; source "$ROOT/../God Of War II/port/hw/pc_window_env.sh"
pc_lock_wait "g1-texslots (gow1 PC reload loop $1)" 14400 || exit 9; trap pc_lock_release EXIT
pc_window_setup "$X" || exit 1
pc_window_watch_start "$O/watch.log" $((S + 120))
cd "$X"; rm -f gow_pad_test_*.ppm
PARK=; [ -n "$MB" ] && PARK="GOW_GS_HW_TEXPARK_MB=$MB"
env GOW_AUDIO_OUT=0 GOW_AUDIO=0 GOW_PC_NOPAD=1 PS2X_GS_WORKER=1 GOW_GS_FINISH_ASINCRONO=1 GOW_SKIP_FMV=1 GOW_PAD_TEST=1 \
  GOW_PERF_DIAG=1 GOW_PERF_FRAME_PC=0x001837B8 GOW_FAST_BOOT=1 $PARK $WENV ${XENV:-} \
  GOW_MC0="$(cygpath -w "$O/card.ps2")" GOW_PAD_GUION_FILE="$(cygpath -w "$O/keys.txt")" GOW_PAD_CAPTURAS="$CAPS" \
  "$GOWDESK" run "$PC_DESKTOP" "$(cygpath -w "$X/ps2EntryRunner.exe")" "$(cygpath -w "$ROOT/disc-usa/SCUS_973.99")" \
  > "$O/log.txt" 2>&1 &
pid=$!; t0=$(date +%s)
while [ $(( $(date +%s) - t0 )) -lt "$S" ] && kill -0 $pid 2>/dev/null; do sleep 1; done
# only the runner started from this bin dir (the gowdesk job object ends with it)
XW=$(cygpath -w "$X/ps2EntryRunner.exe")
powershell -NoProfile -c "Get-CimInstance Win32_Process | Where-Object { \$_.ExecutablePath -eq '$XW' } | ForEach-Object { taskkill /PID \$_.ProcessId /T /F }" >/dev/null 2>&1
wait $pid 2>/dev/null
pc_window_watch_stop "$O/watch.log" && echo "WATCH visible 0" || echo "WATCH: a window was visible"
for f in gow_pad_test_*.ppm; do [ -f "$f" ] && python -I "$ROOT/tools/ppm2png.py" "$f" "$O/${f%.ppm}.png" && rm -f "$f"; done
cd "$ROOT"; rm -f "$O/card.ps2" "$O"/card.ps2.*
grep -a -E "gameplay start|rt-mem\] (inv|ERR)|exhausted" "$O/log.txt" | head -5
grep -a "\[gs-hw-cpu\]" "$O/log.txt" | sed -E 's/.*tex_decodes=([0-9]+).*parked=([0-9]+) parked_mb=([0-9.]+)/\1 \2 \3/' | awk 'NR%12==0 {printf "w%d dec=%s parked=%s mb=%s\n", NR, $1, $2, $3}'
echo PCRELOAD_DONE
