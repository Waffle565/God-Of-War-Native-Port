#!/bin/bash
# fair-long (2026-12-26): one driving step during a GoW 1 session's calibration pause (g1_sess.sh CAL_SECS; run dir
# from port/g1long/cal.dir). Tokens: R<x>,<y>,<s> = right stick (x / y -1..1) for s seconds; w<s> = sleep; any other
# token = a click (A B X Y PLUS MINUS DUP DDOWN DLEFT DRIGHT ...; never HOME / CAPTURE / ZR). Refuses to press anything
# unless GoW 1 is the running title. Ends with a shot <dir>/drive/d<k>.jpg. usage: bash g1_drive.sh <tokens...>
G1="/c/Users/lovas/Claude/God Of War"; G2="/c/Users/lovas/Claude/God Of War II"; O="$G1/port/g1long"; TID=0100D0D0600A0000
S=$(cat "$O/cal.dir" 2>/dev/null) || { echo "no calibration in progress"; exit 1; }
D="$S/drive"; mkdir -p "$D"
Bt() { (cd "$G1" && timeout 60 python -I "$G2/port/hw/redact_run.py" python -I tools/switch_bot.py "$@" 2>/dev/null); }
sl() { python -c "import time,sys; time.sleep(float(sys.argv[1]))" "$1"; }
for tok in "$@"; do
  t=$(Bt title | tr -d '\r\n '); [ "$t" = "$TID" ] || { echo "game not running (title ${t:-none}): stop"; exit 1; }
  case $tok in
    HOME|CAPTURE|ZR) echo "refused: $tok"; continue ;;
    R*,*,*) IFS=, read -r x y s <<< "${tok:1}"
      hx() { python -c "import sys; v=int(max(-1.0,min(1.0,float(sys.argv[1])))*0x7FFF); print(('-0x%X'%-v) if v<0 else ('0x%X'%v))" "$1"; }
      Bt cmd setStick RIGHT $(hx "$x") $(hx "$y") >/dev/null; sl "$s"; Bt cmd setStick RIGHT 0x0 0x0 >/dev/null ;;
    w*) sl "${tok#w}" ;;
    *) Bt click "$tok" >/dev/null; sl 0.5 ;;
  esac
done
k=$(ls "$D"/d*.jpg 2>/dev/null | wc -l); k=$((k + 1))
Bt shot "$D/d$k.jpg" >/dev/null && echo "$D/d$k.jpg"
