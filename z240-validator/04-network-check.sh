#!/bin/bash
echo "=== NETWORK DETECTION TEST ==="
echo ""

echo "Network Controllers:"
lspci | grep -i ethernet

echo ""
echo "Network Interfaces:"
ip link show

echo ""
echo "Driver Info:"
for iface in $(ls /sys/class/net/ | grep -v lo); do
  echo ""
  echo "=== $iface ==="
  ethtool -i $iface 2>/dev/null || echo "No ethtool info"
done
