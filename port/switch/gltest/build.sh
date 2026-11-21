#!/usr/bin/env bash
# Builds gltest.nro (minimal SDL2 + desktop GL triangle) and copies it to Citron's SD card.
set -euo pipefail
export DEVKITPRO=/opt/devkitpro
export PATH=$DEVKITPRO/tools/bin:$DEVKITPRO/devkitA64/bin:$PATH
P=$DEVKITPRO/portlibs/switch
cd "$(dirname "$0")"
aarch64-none-elf-gcc -O2 -march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -ftls-model=local-exec -ffunction-sections -fdata-sections -D__SWITCH__ \
    -I$DEVKITPRO/libnx/include -I$P/include -I$P/include/SDL2 -c main.c -o /root/gltest.o
# same flags and libraries as the CMake link of the game NRO
aarch64-none-elf-g++ -L$DEVKITPRO/libnx/lib -L$P/lib -fPIE -specs=$DEVKITPRO/libnx/switch.specs -o /root/gltest.elf /root/gltest.o \
    -lSDL2 -lEGL -lstdc++ -lglapi -ldrm_nouveau -lnx -lpthread -lm
nacptool --create gltest Waffle565 0.1 /root/gltest.nacp
elf2nro /root/gltest.elf /root/gltest.nro --nacp=/root/gltest.nacp
cp /root/gltest.nro "/mnt/c/Users/lovas/AppData/Roaming/citron/sdmc/switch/gow/gltest.nro"
ls -la /root/gltest.nro
