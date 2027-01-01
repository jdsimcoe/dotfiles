#!/bin/zsh
# Log macOS Bluetooth and sleep/wake events during the HHKB Studio DMK trial.
# Usage: ./monitor-bluetooth.sh [seconds]
# Default: stream until Ctrl-C. Output appends to ~/Library/Logs/hhkb-studio-dmk.log
set -u
logfile="${HOME}/Library/Logs/hhkb-studio-dmk.log"
mkdir -p "$(dirname "$logfile")"
echo "=== monitor start $(date '+%Y-%m-%d %H:%M:%S %Z') ===" | tee -a "$logfile"
system_profiler SPBluetoothDataType 2>/dev/null | tee -a "$logfile" >/dev/null
if [ "${1:-}" != "" ]; then
  timeout "$1" log stream --style compact \
    --predicate 'subsystem CONTAINS[c] "bluetooth" OR process == "bluetoothd" OR eventMessage CONTAINS[c] "HHKB" OR eventMessage CONTAINS[c] "dmk"' \
    2>/dev/null | tee -a "$logfile"
else
  log stream --style compact \
    --predicate 'subsystem CONTAINS[c] "bluetooth" OR process == "bluetoothd" OR eventMessage CONTAINS[c] "HHKB" OR eventMessage CONTAINS[c] "dmk"' \
    2>/dev/null | tee -a "$logfile"
fi
echo "=== monitor stop $(date '+%Y-%m-%d %H:%M:%S %Z') ===" | tee -a "$logfile"
# Sleep/wake history snapshot for correlating reconnects:
pmset -g log 2>/dev/null | grep -E 'Sleep|Wake|DarkWake' | tail -50 >> "$logfile" || true
