#!/bin/bash
echo "=== HDD PERFORMANCE TEST ==="

HDD="/dev/sdb"

echo ""
echo "Sequential Read:"
sudo hdparm -t $HDD

echo ""
echo "Expected: 100-150 MB/s for 7200 RPM"
