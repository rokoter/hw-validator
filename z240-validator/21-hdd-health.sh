#!/bin/bash
echo "=== HDD HEALTH CHECK ==="

HDD="/dev/sdb"  # Adjust if needed

if ! command -v smartctl &> /dev/null; then
    echo "Installing smartmontools..."
    sudo dnf install -y smartmontools
fi

echo ""
echo "SMART Overall Health:"
sudo smartctl -H $HDD

echo ""
echo "SMART Attributes:"
sudo smartctl -A $HDD

echo ""
echo "Power On Hours:"
sudo smartctl -A $HDD | grep "Power_On_Hours"

echo ""
echo "Start/Stop Count:"
sudo smartctl -A $HDD | grep "Start_Stop"

echo ""
echo "Reallocated Sectors (should be 0):"
sudo smartctl -A $HDD | grep "Reallocated"

echo ""
echo "Current Pending Sectors (should be 0):"
sudo smartctl -A $HDD | grep "Current_Pending"

echo ""
echo "Offline Uncorrectable (should be 0):"
sudo smartctl -A $HDD | grep "Offline_Uncorrectable"

echo ""
echo "HDD Temperature:"
sudo smartctl -A $HDD | grep "Temperature"

sudo smartctl -x $HDD > ~/hdd-smart-report.txt 2>&1
echo ""
echo "Full report saved to ~/hdd-smart-report.txt"
