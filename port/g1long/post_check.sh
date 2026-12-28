#!/bin/bash
# fair-series (2026-12-26): read-back after every console session (manager's list), read-only, one lock: waits up to
# 15 min for the console lock, then: GoW II exefs main md5 = CURRENT_DEFAULT (read from G2 docs/status.md; update_comb12 a1b7785a since 2026-12-28 evening, fallback update_comb11d b6136cfe, older fallback update_irxfix 61d8e6a8), switch/gow2 holds only log.txt /
# users / lang (no env.txt, no test card), g1_verify.sh (GoW 1 exefs + env.txt + user cards, GoW II user saves vs
# 2026-12-26_1149), g1_env_restore.sh --check (env.txt b9e9aa2a, no extra name in switch/gow). G2 save_verify.sh is run
# by the G2 session scripts themselves (sess_walk_w.sh EXIT trap). Prints POSTCHECK OK / POSTCHECK FAIL; exit 3 = stop.
G1="/c/Users/lovas/Claude/God Of War"; G2="/c/Users/lovas/Claude/God Of War II"; RED="$G2/port/hw/redact_run.py"
cd "$G1" || exit 1
source "$G2/port/hw/console_lock.sh"; L="$G2/port/switch/console.lock"
for i in $(seq 1 90); do lock_take "$L" "fair-series $(date '+%Y-%m-%d %H:%M') (post-session read-back)" >/dev/null 2>&1 && break; python -c "import time; time.sleep(10)"; done
[ "$(cut -d' ' -f1 "$L" 2>/dev/null)" = fair-series ] || { echo "POSTCHECK: lock not taken in 15 min"; exit 1; }
trap 'lock_release "$L"; rm -rf "$T"' EXIT
T=$(mktemp -d); rc=0
F() { local k; for k in 1 2 3 4; do timeout 600 python -I "$RED" python -I tools/switch_ftp.py "$@" && return 0; python -c "import time; time.sleep(5)"; done; return 1; }
WANT=$(grep '^CURRENT_DEFAULT:' "$G2/docs/status.md" | head -1 | sed 's/.*main_md5=//; s/ .*//')
F get atmosphere/contents/0100D0D0600C0000/exefs/main "$T/main" >/dev/null || rc=3
m=$(md5sum "$T/main" 2>/dev/null | cut -d' ' -f1); echo "GoW II exefs main $m (default $WANT)"; [ "$m" = "$WANT" ] || rc=3
F ls switch/gow2 2>/dev/null | grep -E '^[-d]' > "$T/ls2.txt" || rc=3 # (only listing lines: a retry message once read as a name)
x=$(awk '{print $NF}' "$T/ls2.txt" | tr -d '\r' | grep -vxE 'log.txt|users|lang'); echo "switch/gow2: $(awk '{print $NF}' "$T/ls2.txt" | tr -d '\r' | tr '\n' ' ')"
[ -z "$x" ] || { echo "EXTRA in switch/gow2: $x"; rc=3; }
NOLOCK=1 bash port/g1long/g1_verify.sh 2>&1 | grep -E "G1VERIFY|CHANGED|exefs" | grep -v "^  .*UNCHANGED" ; [ "${PIPESTATUS[0]}" = 0 ] || rc=3
NOLOCK=1 bash port/g1long/g1_env_restore.sh --check || rc=3
if [ $rc = 0 ]; then echo "POSTCHECK OK"; else echo "POSTCHECK FAIL (exit $rc): STOP"; fi
exit $rc
