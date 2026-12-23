#!/bin/bash
# build_base.sh: the A/B base for update_g1pb1 = the same tree without pb1.patch (/root/src-mlang = dips40s + kx1 + ntx)
# and the same VU1 blocks (t4), built incrementally in /root/gow-switch-g1pb; package port/switch/nsp/out/update_g1base.
set -euo pipefail
G=/root/gowr
export DEVKITPRO=/opt/devkitpro DEVKITA64=/opt/devkitpro/devkitA64
export PATH="$DEVKITPRO/tools/bin:$DEVKITA64/bin:$PATH"
cd /root/src-g1pb && patch -R -p1 --no-backup-if-mismatch < $G/port/switch/pb1.patch
nice -n 19 ninja -C /root/gow-switch-g1pb -j1 > /root/gow-switch-g1base.log 2>&1 || { tail -c 3000 /root/gow-switch-g1base.log; echo SB_FAIL; exit 1; }
cp /root/gow-switch-g1pb/ps2xRuntime/ps2EntryRunner.elf /root/elf_g1base.elf
bash $G/port/switch/nsp/make_update_to.sh /root/elf_g1base.elf $G/port/switch/nsp/out/update_g1base | tail -1
md5sum $G/port/switch/nsp/out/update_g1base/atmosphere/contents/0100D0D0600A0000/exefs/main
sync; echo 1 > /proc/sys/vm/drop_caches
echo SB_DONE
