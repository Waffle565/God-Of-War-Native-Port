#!/usr/bin/env bash
# gow2-pcq3 (2026-12-23): docs/gow2-port-back.md s.7 "Queued checks" PC step 2 on the gow1-pb PC exe (port/g1pb/pcbuild.sh):
# tools/zones.py slot 1 (Load of the first save of ref/saves/Mcd002.ps2, ~200 s incl. gameplay) on a copy of the exe
# (captures land next to it) with GOW_IRX_CENSUS=1 GOW_RTMEM_SCAN=40,225,900, silent, minimized, under GoW II's PC lock.
# Output: port/g1pb/pcrun.out + port/g1pb/zones/<timestamp>/ (zone log = the judged run log).
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
G2="$ROOT/../God Of War II"
X=port/g1pb/bin; rm -rf $X; mkdir -p $X; cp ext/PS2Recomp-g1pb/out/build-pc/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe $X/
md5sum $X/ps2EntryRunner.exe
export GOW_AUDIO_OUT=0 GOW_PC_NOPAD=1 GOW_IRX_CENSUS=1 GOW_RTMEM_SCAN=40,225,900
source "$G2/port/hw/pc_lock.sh"; pc_lock_wait "gow2-pcq3 (gow1-pb PC zones slot 1)" 14400 || exit 9; trap pc_lock_release EXIT
python -I tools/zones.py --exe $X/ps2EntryRunner.exe --slots ${SLOTS:-1} --secs ${SECS:-200} --silent --out port/g1pb/zones
echo "ZEXIT=$?"
