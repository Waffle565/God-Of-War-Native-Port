#!/bin/bash
# build_pc.sh: configure (first time) and build the PC runner of the vu1disp worktree (Release, like sw-vu1fast)
export PATH="/c/Program Files (x86)/Microsoft Visual Studio/18/BuildTools/Common7/IDE/CommonExtensions/Microsoft/CMake/CMake/bin:$PATH"
R="C:/Users/lovas/Claude/God Of War"
W="$R/ext/PS2Recomp-kl-vu1disp"
cd "$W"
if [ ! -f out/build-pc/CMakeCache.txt ]; then
  cmake -S . -B out/build-pc -G "Visual Studio 18 2026" -A x64 \
    -DPS2X_VU1_GENERATOR_SOURCE="$R/ref/other-recomp-new/god-of-war-recomp-main/tools/vu1/generar_vu1.cpp" \
    -DPS2X_VU1_MICROCODE_DIR="$R/port/vu1_micro" -DPS2X_VU1N_GEN_OVERRIDE="$R/port/vu1disp/gen/vu1n_gen.py" \
    -DPS2X_BUILD_RECOMP=OFF -DPS2X_BUILD_STUDIO=OFF -DPS2X_ENABLE_AGRESSIVE_LOGS=OFF -DPS2X_ENABLE_DEBUG_UI=OFF \
    -DPS2X_ENABLE_IOP_RPC_TRACE=OFF -DPS2X_ENABLE_RUNTIME_LOGS=OFF -DPS2X_ENABLE_SCCACHE=OFF \
    -DPS2X_DK_SHADERS="$W/ps2xRuntime/src/lib/gs/gpu/gs_dk_shaders_gen.cpp" > "$R/port/vu1disp/cmake_config.log" 2>&1 || { echo configure failed; exit 1; }
fi
cmake --build out/build-pc --config Release --target ps2EntryRunner -- -m > "$R/port/vu1disp/build_pc$1.log" 2>&1
echo "rc=$?"
grep -aE 'error C|error LNK' "$R/port/vu1disp/build_pc$1.log" | head
