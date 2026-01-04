#!/bin/bash
echo "=== STORAGE DETECTION TEST ==="
echo ""

echo "Block Devices:"
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL

echo ""
echo "Detailed Disk Info:"
for disk in /dev/sd?; do
  if [ -b "$disk" ]; then
    echo ""
    echo "=== $disk ==="
    sudo hdparm -I "$disk" 2>/dev/null | grep -E "Model|Serial|LBA|TRIM|SMART" || echo "Could not read $disk"
    echo "SMART Status:"
    sudo smartctl -H "$disk" 2>/dev/null || echo "Install smartmontools: sudo dnf install smartmontools"
  fi
done
