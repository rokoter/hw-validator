#!/bin/bash
echo "=== SSD PERFORMANCE TEST ==="

SSD="/dev/sda"

if ! command -v fio &> /dev/null; then
    echo "Installing fio..."
    sudo dnf install -y fio hdparm
fi

echo ""
echo "Sequential Read (hdparm):"
sudo hdparm -t $SSD

echo ""
echo "Cached Read:"
sudo hdparm -T $SSD

echo ""
echo "FIO Sequential Read Test (60 sec):"
mkdir -p /tmp/ssd-test

sudo fio --name=seq-read \
  --filename=/tmp/ssd-test/testfile \
  --rw=read \
  --bs=1M \
  --size=2G \
  --numjobs=1 \
  --time_based \
  --runtime=60 \
  --group_reporting

rm -rf /tmp/ssd-test

echo ""
echo "Expected SATA SSD: 450-550 MB/s read"
