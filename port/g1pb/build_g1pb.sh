#!/bin/bash
# build_g1pb.sh: GoW1 Switch test build of the GoW II port-back (ext gow1-pb = gow1-switch + gow1-pools + gow1-ram +
# gow1-irxcensus) on /root/src-mlang's generated inputs, -j1 (docs/gow2-port-back.md "Ported").
# Tree /root/src-g1pb, build /root/gow-switch-g1pb, VU1 blocks /root/vu1pregen-t4 (from the D: archive), ELF /root/elf_<tag>.elf,
# package port/switch/nsp/out/update_<tag>.
set -euo pipefail
TAG=${1:-g1pb1}
G=/root/gowr
export DEVKITPRO=/opt/devkitpro DEVKITA64=/opt/devkitpro/devkitA64
export PATH="$DEVKITPRO/tools/bin:$DEVKITA64/bin:$PATH"
if [ ! -d /root/vu1pregen-t4 ]; then
  tar xzf "/mnt/d/Claude Archive/GoW-Archive/wsl/gow1/root-gow1-20261121.tar.gz" -C /root vu1pregen-t4
fi
if [ ! -d /root/src-g1pb ]; then
  cp -a /root/src-mlang /root/src-g1pb
  (cd /root/src-g1pb && patch -p1 --no-backup-if-mismatch < $G/port/switch/pb1.patch)
fi
cd /root/src-g1pb
cmake -S . -B /root/gow-switch-g1pb -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$DEVKITPRO/cmake/Switch.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DPS2X_BUILD_RECOMP=OFF -DPS2X_BUILD_ANALYZER=OFF -DPS2X_BUILD_TEST=OFF -DPS2X_BUILD_STUDIO=OFF \
    -DPS2X_ENABLE_SCCACHE=OFF -DPS2X_ENABLE_DEBUG_UI=OFF -DPS2X_ENABLE_RUNTIME_LOGS=OFF -DPS2X_ENABLE_AGRESSIVE_LOGS=OFF \
    -DPS2X_ENABLE_IOP_RPC_TRACE=OFF -DPS2X_ENABLE_FFMPEG=OFF -DPS2X_VU1_PREGENERATED_DIR=/root/vu1pregen-t4 \
    -DPS2X_DEFAULT_BOOT_ELF=sdmc:/switch/gow/disc-usa/SCUS_973.99 > /root/gow-switch-$TAG.cfg.log 2>&1
nice -n 19 ninja -C /root/gow-switch-g1pb -j1 > /root/gow-switch-$TAG.log 2>&1 || { tail -c 3000 /root/gow-switch-$TAG.log; echo SB_FAIL; exit 1; }
cp /root/gow-switch-g1pb/ps2xRuntime/ps2EntryRunner.elf /root/elf_$TAG.elf
bash $G/port/switch/nsp/make_update_to.sh /root/elf_$TAG.elf $G/port/switch/nsp/out/update_$TAG | tail -2
md5sum $G/port/switch/nsp/out/update_$TAG/atmosphere/contents/0100D0D0600A0000/exefs/main
sync; echo 1 > /proc/sys/vm/drop_caches
echo SB_DONE
