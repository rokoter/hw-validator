#!/bin/bash
echo "=== NETWORK PERFORMANCE TEST ==="

PORT1=$(ip link show | grep "enp" | head -1 | awk '{print $2}' | tr -d ':')

if [ -z "$PORT1" ]; then
    echo "No network interfaces found!"
    exit 1
fi

echo ""
echo "Link Speed & Duplex:"
ethtool $PORT1 | grep -E "Speed|Duplex"

echo ""
echo "Driver & Firmware:"
ethtool -i $PORT1

echo ""
echo "Statistics (checking for errors):"
ethtool -S $PORT1 | grep -E "error|drop|collision" | grep -v ": 0"

echo ""
echo "For full bandwidth test, you need:"
echo "- Second PC or loopback cable"
echo "- Run: iperf3 -s (on server)"
echo "- Run: iperf3 -c <SERVER_IP> -t 30 (on this PC)"
