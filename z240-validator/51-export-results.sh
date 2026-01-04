#!/bin/bash
echo "=== EXPORTING ALL TEST RESULTS ==="

EXPORT_DIR="~/Z240-Test-Results-$(date +%Y%m%d)"
mkdir -p $EXPORT_DIR

cp ~/*.txt $EXPORT_DIR/ 2>/dev/null
cp ~/*.log $EXPORT_DIR/ 2>/dev/null

sudo dmidecode > $EXPORT_DIR/dmidecode-full.txt
lspci -vv > $EXPORT_DIR/lspci-full.txt
dmesg > $EXPORT_DIR/dmesg.txt

tar -czf ~/Z240-Test-Results-$(date +%Y%m%d).tar.gz $EXPORT_DIR/

echo ""
echo "Results exported to:"
echo "  ~/Z240-Test-Results-$(date +%Y%m%d).tar.gz"
echo ""
echo "Transfer this to your main PC for archival!"
