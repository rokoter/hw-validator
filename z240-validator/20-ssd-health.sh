#!/bin/bash
echo "=== SSD HEALTH CHECK ==="

SSD="/dev/sda"  # Adjust if needed

if ! command -v smartctl &> /dev/null; then
    echo "Installing smartmontools..."
    sudo dnf install -y smartmontools
fi

echo ""
echo "SMART Overall Health:"
sudo smartctl -H $SSD

echo ""
echo "SMART Attributes:"
sudo smartctl -A $SSD

echo ""
echo "Power On Hours:"
sudo smartctl -A $SSD | grep "Power_On_Hours"

echo ""
echo "Total Writes (TBW):"
sudo smartctl -A $SSD | grep -i "total.*writ"

echo ""
echo "Wear Leveling / Life Left:"
sudo smartctl -A $SSD | grep -i "wear\|life\|remaining"

echo ""
echo "Reallocated Sectors (should be 0):"
sudo smartctl -A $SSD | grep "Reallocated"

echo ""
echo "SSD Temperature:"
sudo smartctl -A $SSD | grep "Temperature"

sudo smartctl -x $SSD > ~/ssd-smart-report.txt 2>&1
echo ""
echo "Full report saved to ~/ssd-smart-report.txt"
