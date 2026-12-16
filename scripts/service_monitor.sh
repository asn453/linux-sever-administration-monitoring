#!/bin/bash

LOG_FILE="/home/ubuntu/linux-server-monitoring/logs/service_monitor.log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo ""
echo "========== SERVICE CHECK: $(date '+%Y-%m-%d %H:%M:%S') =========="

echo "==================================="
echo "          SERVICE MONITOR          "
echo "==================================="

SERVICES=("ssh" "cron")

for SERVICE in "${SERVICES[@]}"
  do
   status=$(systemctl is-active "$SERVICE")

   if [ "$status" = "active" ]; then
      echo "$SERVICE : RUNNING"
   else
      echo "$SERVICE : NOT RUNNING ($status)"
  fi
done
