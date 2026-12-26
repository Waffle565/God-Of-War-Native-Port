#!/usr/bin/env bash
# g1-nopb (2026-12-26): copy of port/g1pb/pcbuild.sh, logs in port/g1pb/bin_nopb (bin with pb1 reverted, see source.txt)
# gow2-pcq2 (2026-12-23): PC exe of ext gow1-pb (worktree ext/PS2Recomp-g1pb), docs/gow2-port-back.md s.7 "Queued checks"
# PC step 1. Generated inputs first (once): the tar from WSL /root/src-mlang (runner, ps2xIOP/src/native, gs_dk_shaders_gen.cpp).
# Options as ext/PS2Recomp-kl/out/build-pc (logs OFF, tools OFF, VU1 microcode dir + generator source). MSVC -m:1.
set -e
export MSYS2_ENV_CONV_EXCL=CL
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; cd "$ROOT"
free=$(powershell -NoProfile -c "[int]((Get-PSDrive C).Free/1GB)" | tr -d "\r"); [ "$free" -lt 10 ] && { echo "C: < 10 GB, stop"; exit 1; }
ram=$(powershell -NoProfile -c "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB)" | tr -d "\r"); [ "$ram" -lt 6 ] && { echo "free RAM ${ram} GB < 6, stop"; exit 1; }
CMK="/c/Program Files (x86)/Microsoft Visual Studio/18/BuildTools/Common7/IDE/CommonExtensions/Microsoft/CMake/CMake/bin/cmake.exe"
S=ext/PS2Recomp-g1pb; B=$S/out/build-pc; L=port/g1pb/bin_nopb
"$CMK" -S $S -B $B -G "Visual Studio 18 2026" -A x64 \
  -DPS2X_ENABLE_AGRESSIVE_LOGS=OFF -DPS2X_ENABLE_DEBUG_UI=OFF -DPS2X_ENABLE_IOP_RPC_TRACE=OFF -DPS2X_ENABLE_RUNTIME_LOGS=OFF \
  -DPS2X_ENABLE_SCCACHE=OFF -DPS2X_BUILD_RECOMP=OFF -DPS2X_BUILD_TEST=OFF -DPS2X_BUILD_ANALYZER=OFF -DPS2X_BUILD_STUDIO=OFF \
  -DPS2X_ENABLE_FFMPEG=OFF -DPS2X_IOP_BUILD_TESTS=OFF \
  "-DPS2X_VU1_MICROCODE_DIR=$ROOT/port/vu1_micro" \
  "-DPS2X_VU1_GENERATOR_SOURCE=$ROOT/ref/other-recomp-new/god-of-war-recomp-main/tools/vu1/generar_vu1.cpp" \
  > $L/pc_cfg.log 2>&1 || { tail -20 $L/pc_cfg.log; echo CFG_FAILED; exit 1; }
H="$(cygpath -m "${TEMP:-/tmp}")/gow1_msvc_builtin.h"; printf '#pragma once\n#ifdef _MSC_VER\n#define __builtin_expect(e, v) (e)\n#define __builtin_prefetch(...) ((void)0)\n#define __builtin_ia32_pause() ((void)0)\n#endif\n' > "$(cygpath -u "$H")"  # as GoW II port/comb8/pcbuild.sh (+ prefetch / pause: the Switch tree uses them unguarded)
CL="-FI$H" "$CMK" --build $B --config RelWithDebInfo --target ps2EntryRunner -- -m:1 > $L/pc_build.log 2>&1 || true
if grep -aqE 'error C|error LNK|error MSB' $L/pc_build.log; then grep -aE 'error C|error LNK|error MSB' $L/pc_build.log | head -5; echo BUILD_FAILED; exit 1; fi
ls -la $B/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe && echo BUILD_OK
