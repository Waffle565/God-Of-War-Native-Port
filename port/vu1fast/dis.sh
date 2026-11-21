#!/bin/bash
# dis.sh <harness> <function>: instruction mix of one generated function (from <harness>.dis of icount.sh)
cd /root/vu1h
awk -v f="<$2(VU1NativeCtx&)>:" 'index($0, f) {p=1; next} p && /^$/ {exit} p' $1.dis > /root/vu1h/fn.dis
echo "$1 $2: $(wc -l < /root/vu1h/fn.dis) insns"
awk '{print $3}' /root/vu1h/fn.dis | sort | uniq -c | sort -rn | head -${3:-25} | tr '\n' ' '
echo
