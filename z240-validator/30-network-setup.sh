#!/bin/bash
echo "=== NETWORK INTERFACE SETUP ==="

echo "Detected interfaces:"
ip link show | grep -E "enp.*:" | awk '{print $2}'

# Try to auto-detect i350 ports
PORT1=$(ip link show | grep "enp" | head -1 | awk '{print $2}' | tr -d ':')
PORT2=$(ip link show | grep "enp" | tail -1 | awk '{print $2}' | tr -d ':')

if [ -z "$PORT1" ]; then
    echo "No network interfaces found!"
    exit 1
fi

echo ""
echo "Setting up $PORT1 (port 1):"
sudo ip addr add 192.168.1.100/24 dev $PORT1 2>/dev/null || echo "Already configured"
sudo ip link set $PORT1 up
ip addr show $PORT1

if [ -n "$PORT2" ] && [ "$PORT2" != "$PORT1" ]; then
    echo ""
    echo "Setting up $PORT2 (port 2):"
    sudo ip addr add 192.168.2.100/24 dev $PORT2 2>/dev/null || echo "Already configured"
    sudo ip link set $PORT2 up
    ip addr show $PORT2
fi
