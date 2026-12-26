#!/bin/bash
# fair-series (2026-12-26): put GoW 1's env.txt back under its EXACT name and read it back. After g1l_t1, where a put
# of tools/switch/default_env.txt left a stray switch/gow/default_env.txt (switch_ftp.py put keeps the LOCAL file
# name), the source is first copied to a temp dir as env.txt; then: put -> get -> md5 must equal the expected one ->
# switch/gow must hold only the expected names (env.txt, lang, log.txt, play.mcd, users); any other name = FAIL
# (nothing is deleted automatically: the caller looks and decides).
# usage: [NOLOCK=1] bash g1_env_restore.sh [source, default tools/switch/default_env.txt] [md5, default b9e9aa2a...]
#        [NOLOCK=1] bash g1_env_restore.sh --check     (only the md5 read-back of env.txt + the extra-name check)
# Exit 0 = OK, 3 = mismatch / extra file / not read (stop and tell the manager).
G1="/c/Users/lovas/Claude/God Of War"; G2="/c/Users/lovas/Claude/God Of War II"; RED="$G2/port/hw/redact_run.py"
cd "$G1" || exit 1
SRC=tools/switch/default_env.txt; WANT=b9e9aa2a20c807a8dbfac93cf948fdb4; CHECK=0
if [ "${1:-}" = --check ]; then CHECK=1; else SRC=${1:-$SRC}; WANT=${2:-$WANT}; fi
ALLOWED="env.txt lang log.txt play.mcd users"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
sl() { python -c "import time,sys; time.sleep(float(sys.argv[1]))" "$1"; }
F() { local k; for k in 1 2 3 4; do timeout 600 python -I "$RED" python -I tools/switch_ftp.py "$@" && return 0; sl 5; done; return 1; }
if [ -z "${NOLOCK:-}" ]; then
  source "$G2/port/hw/console_lock.sh"; L="$G2/port/switch/console.lock"
  lock_take "$L" "fair-series $(date '+%Y-%m-%d %H:%M') (GoW 1 env.txt restore/check)" >/dev/null || { echo "lock not taken"; exit 1; }
  trap 'lock_release "$L"; rm -rf "$T"' EXIT
fi
if [ $CHECK = 0 ]; then
  [ "$(md5sum "$SRC" | cut -d' ' -f1)" = "$WANT" ] || { echo "ENVRESTORE: source $SRC md5 is not $WANT: nothing put"; exit 3; }
  mkdir -p "$T/up"; cp "$SRC" "$T/up/env.txt"
  F put "$T/up/env.txt" switch/gow >/dev/null || { echo "ENVRESTORE: put failed"; exit 3; }
  sl 2
fi
F get switch/gow/env.txt "$T/back.txt" >/dev/null || { echo "ENVRESTORE: env.txt not read back"; exit 3; }
m=$(md5sum "$T/back.txt" | cut -d' ' -f1)
[ "$m" = "$WANT" ] || { echo "ENVRESTORE: env.txt read back $m, expected $WANT"; exit 3; }
sl 2
F ls switch/gow 2>/dev/null | grep -E '^[-d]' > "$T/ls.txt" || { echo "ENVRESTORE: switch/gow not listed"; exit 3; } # (listing lines only)
extra=$(awk '{print $NF}' "$T/ls.txt" | tr -d '\r' | while read -r n; do case " $ALLOWED " in *" $n "*) ;; *) echo "$n";; esac; done)
[ -z "$extra" ] || { echo "ENVRESTORE: EXTRA name(s) in switch/gow: $extra"; exit 3; }
echo "ENVRESTORE OK: switch/gow/env.txt = $m, switch/gow holds only: $(awk '{print $NF}' "$T/ls.txt" | tr -d '\r' | tr '\n' ' ')"
