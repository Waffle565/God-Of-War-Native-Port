#!/bin/bash
# fair-long (2026-12-26): one GoW 1 long-run session on the INSTALLED update_dips40s (nothing installed, no env.txt
# written), profile "claude", on claude's own card copy (switch/gow/users/<claude uid>/play.mcd). Rules:
# docs/fair-readiness.md "Save safety". Steps:
#  1. console lock (G2 port/hw/console_lock.sh); read-back BEFORE (g1_verify.sh: GoW 1 exefs + env.txt, the user
#     cards of both games); any change: stop.
#  2. claude's card: if claude's folder has no play.mcd, the copy of Waffle565's card from the protected backup
#     (md5 a69bacfb) is put there and read back; else its md5 is recorded.
#  3. nothing may run (an app running could be the user's game): else stop without a key. log.txt deleted, pad pro.
#  4. launch: GoW 1's tile found and selected (tile_g1.py) before A; picker: the 5th card "Claude" (G2 shotcheck user)
#     before its A; title id 0100D0D0600A0000; pad pro; GoW 1 title menu on screen (tools/switch_titlecheck.py, polled
#     ~30 s; hbmenu named) before ANY game key, else HOME-close and stop.
#  5. title -> Carica (DDOWN until menu_g1.py names it, then A) -> newest save of claude's card -> play: X / Y attacks, a right-stick roll now and then, A (death
#     -> continue); a shot every ~30 s; the title is checked before every press; 3 identical shots in a row = hang.
#     port/g1long/stop.req ends the stay early. The bot's left stick does not move Kratos (fair-readiness.md).
#  6. close (HOME, X, A), pull log.txt, check "[switch] saves: .../users/<claude uid>/play.mcd" and the account line,
#     claude's card md5 after, read-back AFTER (always, also after a failure), lock released, report (g1_report.py).
#  NEWGAME=1: Nuova partita instead of Carica (fair-series: the ship, combat + deaths); PASSIVE_EVERY=<s> PASSIVE_SECS=<s>:
#  windows without attacks (death_g1.py spots the death screen -> A = restart from the checkpoint, counted as DEATH k).
#  CAL_SECS=<s>: after the load, no keys until port/g1long/cal.done (the operator drives with g1_drive.sh);
#  RELOAD_SEQ2="<tokens>" RELOAD_SEQ2_FROM=<n>: reloads n and later use RELOAD_SEQ2 instead (e.g. slot 1 after slot 2).
#  RELOAD_SEQ="<tokens>" (or the file port/g1long/reload.seq, read once when it appears) RELOAD_EVERY=<s>: a menu reload (e.g. pause -> quit -> title -> load) every <s> s of the stay.
# usage (from anywhere): [CAL_SECS=600] [RELOAD_SEQ=...] STAY_SECS=1500 bash port/g1long/g1_sess.sh <run name>
G1="/c/Users/lovas/Claude/God Of War"; G2="/c/Users/lovas/Claude/God Of War II"
cd "$G1" || exit 1
O="$G1/port/g1long"; R="$O/${1:?run name}"; mkdir -p "$R"
exec > >(python -I -u "$G2/port/hw/redact_run.py" | tee -a "$R/sess.log") 2>&1
RED="$G2/port/hw/redact_run.py"; SC="$G2/port/cpu2ab/shotcheck.py"
# Real account folder ids: local, gitignored port/g1long/ids.local.sh (docs/publishing.md), never in git.
[ -f "$O/ids.local.sh" ] || { echo "$(date '+%H:%M:%S') port/g1long/ids.local.sh missing (real account ids, local only): not started"; exit 1; }
source "$O/ids.local.sh"
TID=0100D0D0600A0000; CL=$G1_CL
SRC_CARD="D:/Claude Archive/GoW-Saves-Backup/GoW1/2026-12-25_1259/users/$G1_SRC_UID/play.mcd"
SRC_MD5=a69bacfbd86277ab500aebf0fec466c3
sl() { python -c "import time,sys; time.sleep(float(sys.argv[1]))" "$1"; }
B() { local k; for k in 1 2 3; do timeout 60 python -I "$RED" python -I tools/switch_bot.py "$@" 2>/dev/null && return 0; sl 3; done; return 1; }
F() { local k; for k in 1 2 3 4; do timeout 600 python -I "$RED" python -I tools/switch_ftp.py "$@" && return 0; [ "$1" = rm ] && return 1; sl 5; done; return 1; }
title() { B title | tr -d '\r\n '; }
ts() { date '+%H:%M:%S'; }
source "$G2/port/hw/console_lock.sh"; L="$G2/port/switch/console.lock"
lock_take "$L" "fair-long $(date '+%Y-%m-%d %H:%M') (GoW 1 long run $1)" >/dev/null || { echo "$(ts) console lock held: not started"; exit 1; }
STARTED=0
finish() {
  trap - EXIT INT TERM
  if [ $STARTED = 1 ]; then
    local t; t=$(title)
    if [ "$t" = "$TID" ]; then echo "$(ts) closing GoW 1"; home_close; else echo "$(ts) GoW 1 not running at the end (title ${t:-none})"; B shot "$R/end_state.jpg" >/dev/null; fi
    sl 3
    F get switch/gow/log.txt "$R/log.txt" >/dev/null || echo "log not pulled"
    if grep -aq "^\[switch\] saves: sdmc:/switch/gow/users/$CL/play.mcd" "$R/log.txt" 2>/dev/null && grep -aq "^\[switch\] account $CL 'Claude'" "$R/log.txt"; then
      echo "profile check ok: account Claude, card users/<claude>/play.mcd"
    else echo "PROFILE CHECK FAIL: log has no claude card line"; grep -a "^\[switch\] saves" "$R/log.txt" | head -2; fi
    F get switch/gow/users/$CL/play.mcd "$R/claude_after.mcd" >/dev/null && echo "claude card after: $(md5sum "$R/claude_after.mcd" | cut -d' ' -f1)"
  fi
  echo "$(ts) read-back AFTER"
  NOLOCK=1 bash "$O/g1_verify.sh" || touch "$O/stop.req"
  [ -z "${G1_TOP:-}" ] && { NOLOCK=1 bash "$O/g1_env_restore.sh" --check || touch "$O/stop.req"; } # env.txt b9e9aa2a + no extra name in switch/gow
  F ls switch/gow > "$R/final_ls.txt" 2>&1; F ls switch/gow2 >> "$R/final_ls.txt" 2>&1
  lock_release "$L"
  [ -s "$R/log.txt" ] && python -I "$O/g1_report.py" "$R"
  echo "$(ts) SESSION END"
  exit 0
}
trap finish EXIT INT TERM
home_close() {
  local k; for k in 1 2 3 4; do B click HOME; sl 5; B shot "$R/h_$k.jpg" >/dev/null; [ "$(stat -c %s "$R/h_$k.jpg")" -gt 150000 ] && break; done
  B click X; sl 2; B click A; sl 3
}
fail() { echo "LAUNCH CHECK FAIL: $1"; local t; t=$(title); [ "$t" = "$TID" ] && home_close; exit 1; }

echo "$(ts) read-back BEFORE"
NOLOCK=1 bash "$O/g1_verify.sh" || { touch "$O/stop.req"; echo "READ-BACK BEFORE NOT OK: stop"; exit 1; }
# 2. claude's card
F ls switch/gow/users/$CL > "$R/claude_ls.txt" 2>&1
if grep -q " play.mcd" "$R/claude_ls.txt"; then
  F get switch/gow/users/$CL/play.mcd "$R/claude_before.mcd" >/dev/null || { echo "claude card not read: stop"; exit 1; }
  echo "claude card present, md5 $(md5sum "$R/claude_before.mcd" | cut -d' ' -f1)"
else
  mkdir -p "$R/card"; cp "$SRC_CARD" "$R/card/play.mcd"
  [ "$(md5sum "$R/card/play.mcd" | cut -d' ' -f1)" = $SRC_MD5 ] || { echo "source card md5 wrong: stop"; exit 1; }
  F put "$R/card/play.mcd" switch/gow/users/$CL >/dev/null || { echo "card put failed: stop"; exit 1; }
  F get switch/gow/users/$CL/play.mcd "$R/claude_before.mcd" >/dev/null
  m=$(md5sum "$R/claude_before.mcd" | cut -d' ' -f1); echo "claude card copied (Waffle565's backup copy), read back $m"
  [ "$m" = $SRC_MD5 ] || { echo "claude card read-back wrong: stop"; exit 1; }
fi
# 3. nothing may run
t=$(title); case "$t" in ""|0|0000000000000000) ;; *) echo "an app is running ($t): maybe the user's: stop, no key"; exit 1 ;; esac
F rm switch/gow/log.txt >/dev/null 2>&1
B pad pro >/dev/null
# 4. launch
for k in 1 2 3 4 5 6; do # (the selection border pulses: retry until it is clear)
  B shot "$R/0_home.jpg" >/dev/null
  o=$(python "$O/tile_g1.py" "$R/0_home.jpg"); echo "$o"
  g=$(printf '%s' "$o" | sed -n 's/.*g1=\(-\?[0-9]\+\).*/\1/p'); s=$(printf '%s' "$o" | sed -n 's/.*sel=\(-\?[0-9]\+\).*/\1/p')
  [ "${g:--1}" -ge 0 ] && [ "${s:--1}" -ge 0 ] && break; sl 0.7
done
[ "${g:--1}" -ge 0 ] && [ "${s:--1}" -ge 0 ] || { echo "LAUNCH CHECK FAIL: GoW 1 tile or the selection not found (no key)"; exit 1; }
for k in $(seq $((g - s))); do B click DRIGHT; sl 0.8; done
ok=0; for k in 1 2 3 4 5 6; do B shot "$R/0_tile.jpg" >/dev/null; python "$O/tile_g1.py" "$R/0_tile.jpg" && { ok=1; break; }; sl 0.7; done
[ $ok = 1 ] || { echo "LAUNCH CHECK FAIL: GoW 1 tile not selected (no A)"; exit 1; }
STARTED=1
B click A; sl 6
t=$(title); case "$t" in ""|0|0000000000000000) ;; *) fail "title $t running before the picker" ;; esac
for k in 1 2 3 4; do B click DRIGHT; sl 0.5; done
sl 1; B shot "$R/0_user.jpg" >/dev/null
if ! python "$SC" user "$R/0_user.jpg"; then B click B; sl 3; fail "picker card is not Claude (backed out)"; fi
B click A; sl 8
t=$(title); [ "$t" = "$TID" ] || { B shot "$R/fail.jpg" >/dev/null; fail "running title ${t:-none} is not GoW 1"; }
B pad pro >/dev/null
ok=0
for k in $(seq 1 12); do
  B shot "$R/0_game_$k.jpg" >/dev/null
  if python tools/switch_titlecheck.py "$R/0_game_$k.jpg"; then ok=1; break; fi
  python "$SC" hbmenu "$R/0_game_$k.jpg" >/dev/null && fail "the Homebrew menu is on screen under GoW 1's title id (no key)"
  sl 2
done
[ $ok = 1 ] || fail "GoW 1 title menu not recognised within ~30 s (no game key)"
echo "$(ts) launch check ok: tile GoW 1, picker Claude, title id, GoW 1 title menu (shot $k)"
T0=$(date +%s)
pick_entry() { # <shot prefix> <carica|nuova>: positive check that the title menu shows that entry before any A (g1l_t1
  # pressed A on "Nuova partita": the menu had not reacted to the DDOWN yet). Each try: shot -> menu_g1.py; the wanted
  # entry = done; the other one = DDOWN (to Carica) / DUP (to Nuova partita); unclear = DUP after a second unclear shot.
  local k m u=0 w=$2
  for k in 1 2 3 4 5 6 7; do
    [ "$(title)" = "$TID" ] || return 1
    B shot "${1}_$k.jpg" >/dev/null
    python tools/switch_titlecheck.py "${1}_$k.jpg" >/dev/null || { echo "$(ts) title menu not on screen at $w try $k"; return 1; }
    m=$(python "$O/menu_g1.py" "${1}_$k.jpg" "$w"); echo "$(ts) try $k $m"
    case "$m" in
      *"-> $w") return 0 ;;
      *"-> nuova") B click DDOWN >/dev/null ;;
      *"-> carica") B click DUP >/dev/null ;;
      *) u=$((u + 1)); [ $((u % 2)) = 0 ] && B click DUP >/dev/null ;;
    esac
    sl 1.5
  done
  return 1
}
pick_carica() { pick_entry "$1" carica; }
DEATHS=0
death_check() { # <shot>: the death screen -> A (Riparti dall'ultimo checkpoint is the default row), counted
  python "$O/death_g1.py" "$1" >/dev/null || return 1
  DEATHS=$((DEATHS + 1)); echo "$(ts) DEATH $DEATHS ($(basename "$1")): A = restart from the last checkpoint"
  [ "$(title)" = "$TID" ] && B click A >/dev/null; sl 3; return 0
}
if [ "${NEWGAME:-0}" = 1 ]; then # fair-series: NEWGAME=1 = Nuova partita (confirmed on screen) -> default difficulty (Eroe / normale) -> the ship (combat, deaths)
  pick_entry "$R/1_nuova" nuova || fail "title menu: Nuova partita not confirmed on screen (A not pressed)"
  B click A; sl 4; B shot "$R/1_diff.jpg" >/dev/null
  B click A; sl 25; B shot "$R/1_ingame.jpg" >/dev/null
  echo "$(ts) new game pressed ($(( $(date +%s) - T0 )) s after the title check)"
else
# 5. load the newest save
pick_carica "$R/1_carica" || fail "title menu: Carica not confirmed on screen (A not pressed)"
B click A; sl 4; B shot "$R/1_load.jpg" >/dev/null
B click A; sl 4; B shot "$R/1_load2.jpg" >/dev/null
B click A; sl 25; B shot "$R/1_ingame.jpg" >/dev/null
echo "$(ts) load pressed ($(( $(date +%s) - T0 )) s after the title check)"
fi
if [ -n "${CAL_SECS:-}" ]; then # calibration: no keys from here; the operator drives with g1_drive.sh until cal.done
  echo "$R" > "$O/cal.dir"; c0=$(date +%s); echo "$(ts) calibration pause (up to $CAL_SECS s, g1_drive.sh, then touch cal.done)"
  until [ -f "$O/cal.done" ] || [ $(( $(date +%s) - c0 )) -ge "$CAL_SECS" ] || [ -f "$O/stop.req" ]; do sl 5; done
  rm -f "$O/cal.done" "$O/cal.dir"; echo "$(ts) calibration end after $(( $(date +%s) - c0 )) s"
fi
reload() { # RELOAD_SEQ tokens: a click, wN = sleep, S = shot, T = shot + GoW 1 title-menu check (the rest dropped if not), C = DDOWN until the menu shows Carica (menu_g1.py; dropped if not); the title is checked before every click
  local tok k=0 seq=$RELOAD_SEQ; echo "$(ts) reload $1 start"
  [ -n "${RELOAD_SEQ2:-}" ] && [ "$1" -ge "${RELOAD_SEQ2_FROM:-999999}" ] && seq=$RELOAD_SEQ2 && echo "$(ts) reload $1 uses RELOAD_SEQ2"
  for tok in $seq; do
    case $tok in
      w*) sl "${tok#w}" ;;
      S) k=$((k + 1)); B shot "$R/rl$1_$k.jpg" >/dev/null ;;
      T) k=$((k + 1)); B shot "$R/rl$1_$k.jpg" >/dev/null # the GoW 1 title menu must be on screen, else the rest is dropped
         python tools/switch_titlecheck.py "$R/rl$1_$k.jpg" >/dev/null || { echo "$(ts) reload $1: title menu not seen, sequence dropped"; return 0; } ;;
      C) k=$((k + 1)); pick_carica "$R/rl$1_${k}c" || { echo "$(ts) reload $1: Carica not confirmed, sequence dropped"; return 0; } ;; # DDOWN until Carica
      *) [ "$(title)" = "$TID" ] || return 1; B click "$tok" >/dev/null; sl 0.6 ;;
    esac
  done
  echo "$(ts) reload $1 sequence done"
}
prev=""; same=0; n=0; t1=$(date +%s); last=0; lastrl=$(date +%s); nrl=0; lastpv=$(date +%s); npv=0
passive() { # PASSIVE_SECS s without attacks (enemies may kill Kratos): a shot every 5 s, the death screen -> A
  local p0; p0=$(date +%s); npv=$((npv + 1)); echo "$(ts) passive window $npv (${PASSIVE_SECS:-60} s, no attacks)"
  while [ $(( $(date +%s) - p0 )) -lt "${PASSIVE_SECS:-60}" ]; do
    [ "$(title)" = "$TID" ] || return 1
    B shot "$R/pv.jpg" >/dev/null; death_check "$R/pv.jpg" && cp "$R/pv.jpg" "$R/death_$DEATHS.jpg"; sl 5
  done
}
while [ $(( $(date +%s) - t1 )) -lt "${STAY_SECS:-1500}" ]; do
  [ -f "$O/stop.req" ] && { echo "$(ts) stop.req: stay ends"; break; }
  t=$(title); [ "$t" = "$TID" ] || { echo "$(ts) GAME NOT RUNNING (title ${t:-none}) after $(( $(date +%s) - t1 )) s: crash?"; break; }
  [ -z "${RELOAD_SEQ:-}" ] && [ -f "$O/reload.seq" ] && RELOAD_SEQ=$(grep -v "^#" "$O/reload.seq" | tr "\n" " ") && echo "$(ts) reload sequence from reload.seq: $RELOAD_SEQ"
  if [ -n "${RELOAD_SEQ:-}" ] && [ $(( $(date +%s) - lastrl )) -ge "${RELOAD_EVERY:-300}" ]; then
    nrl=$((nrl + 1)); reload $nrl || { echo "$(ts) GAME NOT RUNNING during reload $nrl"; break; }; lastrl=$(date +%s); continue
  fi
  if [ -n "${PASSIVE_EVERY:-}" ] && [ $(( $(date +%s) - lastpv )) -ge "$PASSIVE_EVERY" ]; then
    passive || { echo "$(ts) GAME NOT RUNNING in passive window $npv"; break; }; lastpv=$(date +%s); continue
  fi
  n=$((n + 1))
  case $((n % 8)) in
    3) d=$(( (n / 8) % 4 )); case $d in 0) x=0x7FFF y=0;; 1) x=-0x7FFF y=0;; 2) x=0 y=0x7FFF;; *) x=0 y=-0x7FFF;; esac
       B cmd setStick RIGHT $x $y >/dev/null; sl 0.6; B cmd setStick RIGHT 0x0 0x0 >/dev/null ;;
    7) B click A >/dev/null ;;
    5) B click Y >/dev/null ;;
    *) B click X >/dev/null ;;
  esac
  sl 1.2
  if [ $(( $(date +%s) - last )) -ge 30 ]; then
    last=$(date +%s); f="$R/stay_$(printf '%04d' $(( last - t1 ))).jpg"; B shot "$f" >/dev/null
    if [ -n "$prev" ] && python -c "
import sys
from PIL import Image, ImageChops, ImageStat
a, b = (Image.open(p).convert('L').resize((160, 90)) for p in sys.argv[1:3])
sys.exit(0 if ImageStat.Stat(ImageChops.difference(a, b)).mean[0] < 1.0 else 1)" "$prev" "$f"; then same=$((same + 1)); else same=0; fi
    prev=$f; death_check "$f" && same=0
    [ $same -ge 3 ] && { echo "$(ts) HANG: 4 identical shots in a row ($f)"; touch "$O/stop.req"; break; }
  fi
done
echo "$(ts) stay done: $(( $(date +%s) - t1 )) s, $n presses, $DEATHS deaths seen (death screen -> A), $npv passive windows"
