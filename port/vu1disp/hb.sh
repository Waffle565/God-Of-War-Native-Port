#!/bin/bash
# hb.sh <arch> <name> <gen dir relative to the root>: build the replay harness with the vu1disp worktree runtime
R="/mnt/c/Users/lovas/Claude/God Of War"
bash "$R/tools/vu1_harness/build.sh" "$1" "$2" "$R/ext/PS2Recomp-kl-vu1disp" "$R/$3" 2>&1 | grep -E "error|Error|^-r" | head -30
