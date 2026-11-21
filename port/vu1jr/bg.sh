#!/bin/bash
# bg.sh <log name> <script> [args...]: run a vu1jr script detached inside WSL (survives a dropped wsl session); log in port/vu1jr/<log name>, "DONE rc" at the end
H="/mnt/c/Users/lovas/Claude/God Of War/port/vu1jr"
log="$H/$1"; shift
setsid nohup bash -c "bash \"$H/$1\" ${*:2} > \"$log\" 2>&1; echo DONE \$? >> \"$log\"" > /dev/null 2>&1 < /dev/null &
echo started
