#!/bin/bash
LOG_FILE="/home/ubuntu/linux-server-monitoring/logs/health_check.log"

exec > >(tee -a "$LOG_FILE") 2>&1

echo ""
echo "========== CHECK STARTED: $(date '+%Y-%m-%d %H:%M:%S') =========="


echo "===================================="
echo "       SERVER HEALTH REPORT         "
echo "===================================="

echo "Hostname: $(hostname)"
echo "Current date: $(date)"
echo "Uptime: $(uptime -p)"

echo""
echo "CPU Information"
cpu_usage=$(mpstat 1 5 | awk '/Average:/ && $2 == "all" {printf "%.2f\n", 100-$NF}')
echo "CPU_USAGE: ${cpu_usage}%"

echo ""
echo "MEMORY INFORMATION"

TOTAL_MEMORY=$(free -m | awk '/Mem:/ {print $2}')
USED_MEMORY=$(free -m | awk '/Mem:/ {print $3}')
AVAILABLE_MEMORY=$(free -m | awk '/Mem:/ {print $7}')

MEMORY_USAGE=$(awk -v total="$TOTAL_MEMORY" -v available="$AVAILABLE_MEMORY" 'BEGIN {if (total > 0) printf "%.2f", ((total-available)/total)*100; else print "0.00"}')

echo "Total Memory: ${TOTAL_MEMORY} MB"
echo "Used Memory: ${USED_MEMORY} MB"
echo "Available Memory: ${AVAILABLE_MEMORY} MB"
echo "Memory Usage: ${MEMORY_USAGE}%"

echo ""
echo "DISK INFORMATION"

DISK_USAGE=$(df -h / | awk 'NR==2 {gsub("%","",$5); print $5}')
DISK_AVAILABLE=$(df -h / | awk 'NR==2 {print $4}')

echo "Root Filesystem Usage: ${DISK_USAGE}%"
echo "Available Disk Space: ${DISK_AVAILABLE}"

echo ""
echo "INODE INFORMATION"

INODE_USAGE=$(df -i / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Inode Usage: ${INODE_USAGE}%"

ALERT_COUNT=0

check_threshold(){
  local NAME="$1"
  local VALUE="$2"
  local WARNING="$3"
  local CRITICAL="$4"

  if awk -v value="$VALUE" -v threshold="$CRITICAL" \
    'BEGIN {exit !(value >= threshold)}'; then
    echo "CRITICAL: $NAME usage is ${VALUE}%"
    ((ALERT_COUNT++))
  elif awk -v value="$VALUE" -v warning="$WARNING" \
    'BEGIN {exit !(value >= warning)}'; then
    echo "WARNING: $NAME usage is ${VALUE}%"
    ((ALERT_COUNT++))
  else
    echo "OK: $NAME usuage is ${VALUE}%"
  fi
}


echo ""
echo "RESOURCE HEALTH STATUS"

check_threshold "CPU" "$cpu_usage" 70 90
check_threshold "Memory" "$MEMORY_USAGE" 70 90
check_threshold "Disk" "$DISK_USAGE" 70 90
check_threshold "Inode" "$INODE_USAGE" 70 90

echo ""
echo "TOTAL ALERTS: $ALERT_COUNT"
