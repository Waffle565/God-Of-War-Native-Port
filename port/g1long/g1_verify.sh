#!/bin/bash
# fair-long (2026-12-26): READ-ONLY read-back for GoW 1 console sessions (LIST / RETR only, through G2
# port/cpu2ab/save_one.py VERIFY mode + G2 port/hw/redact_run.py; one file per connection with retries):
#   - GoW 1's installed exefs (main a9bd347c, main.npdm a3143223) and switch/gow/env.txt (FAILGT, b9e9aa2a);
#   - GoW 1's old shared play.mcd and the user cards of Waffle565 and piggy (each folder on its own, so claude's own
#     card copy does not count as a change);
#   - GoW II's user saves (switch/gow2/users) against its protected manifest.
# Manifests: port/g1long/manifests/ (no account ids) and port/g1long/manifests.local/ (the per-account ones, real ids:
# local, gitignored, docs/publishing.md); ids from port/g1long/ids.local.sh. All derived from D:\Claude Archive\GoW-Saves-Backup (only read).
# Prints G1VERIFY OK / G1VERIFY CHANGED; exit 3 on any change or failed read (the caller stops at once).
# NOLOCK=1: the caller already holds the console lock.
G1="/c/Users/lovas/Claude/God Of War"; G2="/c/Users/lovas/Claude/God Of War II"
M="$G1/port/g1long/manifests"; ML="$G1/port/g1long/manifests.local"; SO="$G2/port/cpu2ab/save_one.py"; RED="$G2/port/hw/redact_run.py"
T="$G1/port/g1long/.verify_tmp"
cd "$G1" || exit 1
if [ -z "${NOLOCK:-}" ]; then
  source "$G2/port/hw/console_lock.sh"; L="$G2/port/switch/console.lock"
  lock_take "$L" "fair-long $(date '+%Y-%m-%d %H:%M') (GoW 1 read-back)" >/dev/null || { echo "lock not taken"; exit 1; }
  trap 'lock_release "$L"' EXIT
fi
pause() { python -c "import time; time.sleep(10)"; }
rc=0
one() { # <manifest> <sd dir> [keep]
  local out r
  out=$(VERIFY="$1" python -I -u "$SO" "$2" "$T" ${3:+"$3"} 2>&1 | python -I -u "$RED"); r=${PIPESTATUS[0]}
  printf '%s\n' "$out" | grep -E "CHANGED|UNCHANGED|files listed|rror" | sed "s#^#  [$2] #"
  [ "$r" = 0 ] || rc=3
  pause
}
one "$M/exefs.txt" atmosphere/contents/0100D0D0600A0000/exefs
one "${G1_TOP:-$M/gow_top.txt}" switch/gow play.mcd,env.txt  # G1_TOP=$M/gow_top_texpark.txt while the TEXPARK test env.txt is on
[ -f "$G1/port/g1long/ids.local.sh" ] || { echo "port/g1long/ids.local.sh missing (real account ids, local only)"; rc=3; }
[ -f "$G1/port/g1long/ids.local.sh" ] && source "$G1/port/g1long/ids.local.sh"
for u in ${G1_VERIFY_UIDS:-}; do one "$ML/user_$u.txt" "switch/gow/users/$u"; done
one "D:/Claude Archive/GoW-Saves-Backup/GoW2/2026-12-26_1149/manifest.txt" switch/gow2/users
rm -rf "$T"
if [ $rc = 0 ]; then echo "G1VERIFY OK"; else echo "G1VERIFY CHANGED or not read (exit $rc): STOP"; fi
exit $rc
