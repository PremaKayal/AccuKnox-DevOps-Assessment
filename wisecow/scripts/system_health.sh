#!/usr/bin/env bash
set -euo pipefail
LOG="${LOG:-./system_health.log}"
CPU_LIMIT="${CPU_LIMIT:-80}"
MEM_LIMIT="${MEM_LIMIT:-80}"
DISK_LIMIT="${DISK_LIMIT:-80}"
# CPU usage is calculated from two /proc/stat samples.
read -r _ u n s idle io irq soft steal rest < /proc/stat
idle1=$((idle+io)); total1=$((u+n+s+idle+io+irq+soft+steal))
sleep 1
read -r _ u n s idle io irq soft steal rest < /proc/stat
idle2=$((idle+io)); total2=$((u+n+s+idle+io+irq+soft+steal))
dt=$((total2-total1)); di=$((idle2-idle1))
cpu=$((dt>0 ? 100*(dt-di)/dt : 0))
mem=$(free | awk '/^Mem:/ {printf "%.0f", 100*$3/$2}')
disk=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
processes=$(ps -e --no-headers | wc -l)
limit="${PROCESS_LIMIT:-300}"
printf '%s CPU=%s%% MEM=%s%% DISK=%s%% PROCESSES=%s
' "$(date -Is)" "$cpu" "$mem" "$disk" "$processes" | tee -a "$LOG"
for metric in CPU MEM DISK PROCESSES; do
  case "$metric" in CPU) value=$cpu; threshold=$CPU_LIMIT;; MEM) value=$mem; threshold=$MEM_LIMIT;; DISK) value=$disk; threshold=$DISK_LIMIT;; PROCESSES) value=$processes; threshold=$limit;; esac
  if ((value > threshold)); then echo "ALERT: $metric $value exceeds $threshold" | tee -a "$LOG"; fi
done
