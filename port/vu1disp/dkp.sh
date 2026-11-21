#!/bin/bash
# dkp.sh: compile one generated part with the Switch compiler (devkitA64), as the console build would
R=/root/vu1h/rt_d7a
S=$(ls -d /root/gow-switch-build*/_deps/sse2neon-src | head -1)
/opt/devkitpro/devkitA64/bin/aarch64-none-elf-g++ -std=c++20 -O2 -fsigned-char -ffp-contract=off -march=armv8-a+crc+crypto -mtune=cortex-a57 -D__SWITCH__ -D_GNU_SOURCE -fPIE -DUSE_SSE2NEON -DSSE2NEON_PRECISE_MINMAX=1 -DSSE2NEON_PRECISE_DIV=1 -DSSE2NEON_PRECISE_SQRT=1 -DSSE2NEON_PRECISE_DP=1 -I$S -I$R/include -I$R/include/runtime -I$R/src/lib -c /root/vu1h/gen_d7a/vu1n_part0.cpp -o /tmp/dkp0.o 2>&1 | head -20
echo "rc=${PIPESTATUS[0]}"; ls -la /tmp/dkp0.o
