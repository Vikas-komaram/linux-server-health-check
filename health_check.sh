#!/usr/bin/env bash
# Usage: ./health_check.sh   (override: CPU_LIMIT=70 SERVICES="ssh nginx" ./health_check.sh)
set -u
CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
SERVICES=${SERVICES:-"ssh cron"}
LOG=${LOG:-"$HOME/health_check.log"}

log() { echo "$(date '+%F %T') [$1] $2" | tee -a "$LOG"; }
check() { if [ "$2" -ge "$3" ]; then log WARN "$1 ${2}% (limit $3%)"; else log OK "$1 ${2}%"; fi; }
cpu_sample() { awk '/^cpu /{idle=$5+$6; t=0; for(i=2;i<=9;i++) t+=$i; print t, idle}' /proc/stat; }

read -r t1 i1 <<< "$(cpu_sample)"; sleep 1; read -r t2 i2 <<< "$(cpu_sample)"
dt=$((t2 - t1)); [ "$dt" -gt 0 ] || dt=1
check CPU $(( 100 * (dt - (i2 - i1)) / dt )) "$CPU_LIMIT"
check Memory "$(free | awk '/^Mem:/{printf "%d", ($2-$7)*100/$2}')" "$MEM_LIMIT"
check "Disk /" "$(df -P / | awk 'NR==2{gsub("%",""); print $5}')" "$DISK_LIMIT"

for s in $SERVICES; do
  if systemctl is-active --quiet "$s" 2>/dev/null; then log OK "service $s running"
  else log WARN "service $s not running"; fi
done
