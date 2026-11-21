#!/bin/bash
# rerun.sh <records> <arm harnesses...>: icb totals only
for b in "${@:2}"; do bash "/mnt/c/Users/lovas/Claude/God Of War/port/vu1disp/icb.sh" $1 $b | head -1; done
