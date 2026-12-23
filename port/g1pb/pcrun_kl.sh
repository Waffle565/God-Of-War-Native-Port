#!/usr/bin/env bash
# gow2-pcq3: the same zones.py run as pcrun.sh on the PC exe of ext/PS2Recomp-kl (Nov 9, the GoW1 base) to place a failure
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
X=port/g1pb/bin_kl; rm -rf $X; mkdir -p $X; cp ext/PS2Recomp-kl/out/build-pc/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe $X/
export GOW_AUDIO_OUT=0 GOW_PC_NOPAD=1
source "$ROOT/../God Of War II/port/hw/pc_lock.sh"; pc_lock_wait "gow2-pcq3 (gow1 kl PC zones slot 1)" 14400 || exit 9; trap pc_lock_release EXIT
python -I tools/zones.py --exe $X/ps2EntryRunner.exe --slots ${SLOTS:-1} --secs ${SECS:-200} --silent --out port/g1pb/zones_kl
echo "ZEXIT=$?"
