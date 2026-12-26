#!/usr/bin/env bash
# stop the bin_nopb build (MSBuild / cl / link started under it) if free RAM < 6 GB
while kill -0 $1 2>/dev/null; do
  r=$(powershell -NoProfile -c "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB)" | tr -d "\r")
  echo "$(date +%T) ram $r" >> "$2"
  if [ "$r" -lt 6 ]; then echo "$(date +%T) RAM < 6 GB, stopping" >> "$2"; kill $1; powershell -NoProfile -c "Get-CimInstance Win32_Process -Filter \"Name='cmake.exe'\" | Where-Object { \$_.CommandLine -like '*PS2Recomp-g1pb*' } | ForEach-Object { taskkill /PID \$_.ProcessId /T /F }" >/dev/null 2>&1; break; fi
  sleep 20
done
