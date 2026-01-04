#!/bin/bash
echo "=== FULL SYSTEM STRESS TEST (60 min) ==="
echo "This will stress CPU, Memory, and Disk simultaneously"
echo ""

if ! command -v stress-ng &> /dev/null; then
    echo "Installing stress-ng..."
    sudo dnf install -y stress-ng
fi

read -p "Press Enter to start 60-minute stress test..."

LOG="~/stress-test-$(date +%Y%m%d-%H%M%S).log"

(
  while true; do
    date >> $LOG
    sensors >> $LOG 2>&1
    cat /proc/loadavg >> $LOG
    sleep 60
  done
) &
MONITOR_PID=$!

stress-ng \
  --cpu 4 \
  --vm 2 \
  --vm-bytes 3G \
  --io 2 \
  --hdd 1 \
  --timeout 3600s \
  --metrics-brief \
  | tee -a $LOG

kill $MONITOR_PID 2>/dev/null

echo ""
echo "Stress test complete!"
echo "Log saved to: $LOG"
echo ""
grep -i "error\|fail\|throttle" $LOG || echo "No errors found!"
