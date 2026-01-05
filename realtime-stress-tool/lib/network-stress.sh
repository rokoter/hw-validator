#!/bin/bash
# Network Stress Generator
# Simulates network load similar to EtherCAT/Modbus traffic
# Author: RoKoTer
# License: MIT

DURATION=${1:-300}
TARGET=${2:-127.0.0.1}

echo "[NETWORK STRESS] Starting network stress for ${DURATION}s"
echo "[NETWORK STRESS] Target: $TARGET"

# Calculate end time
END_TIME=$(($(date +%s) + DURATION))

# Function to generate network load
generate_load() {
    local target=$1
    local duration=$2
    
    # Use ping flood to localhost (simulates EtherCAT packet rate)
    # EtherCAT typically runs at 1kHz (1000 packets/sec)
    # Ping flood generates similar packet rates
    
    timeout "${duration}s" ping -f -q -c 1000000 "$target" > /dev/null 2>&1 &
    local ping_pid=$!
    
    # Also generate some UDP traffic (simulates Modbus)
    if command -v nc &> /dev/null; then
        for i in {1..10}; do
            (echo "MODBUS_SIMULATION_PACKET" | nc -u -w1 "$target" 10502 > /dev/null 2>&1) &
            sleep 0.1
        done
    fi
    
    # Wait for ping to finish
    wait $ping_pid 2>/dev/null
}

# Run network stress
REMAINING=$DURATION
while [ $REMAINING -gt 0 ]; do
    # Run in chunks to allow monitoring
    CHUNK=$((REMAINING < 30 ? REMAINING : 30))
    generate_load "$TARGET" "$CHUNK"
    REMAINING=$((REMAINING - CHUNK))
done

echo "[NETWORK STRESS] Network stress completed"
echo "[NETWORK STRESS] Packets sent: ~$((DURATION * 1000)) (approximate)"
