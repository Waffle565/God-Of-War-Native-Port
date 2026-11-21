#!/bin/bash
# bb.sh <name> <gen dir>: build x86 <name>x and aarch64 <name>a harnesses (vu1jr runtime)
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1jr"
cd "$H"
REBUILD=1 bash hb.sh x86 ${1}x $2
REBUILD=1 bash hb.sh arm ${1}a $2
