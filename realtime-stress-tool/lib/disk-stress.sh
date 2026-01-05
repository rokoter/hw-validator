#!/bin/bash
# Disk I/O Stress Generator
# Simulates disk load similar to G-code streaming and logging
# Author: RoKoTer
# License: MIT

DURATION=${1:-300}
TEMP_DIR=$(mktemp -d)
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

echo "[DISK STRESS] Starting disk I/O stress for ${DURATION}s"
echo "[DISK STRESS] Temp directory: $TEMP_DIR"

# Cleanup function
cleanup() {
    echo "[DISK STRESS] Cleaning up..."
    rm -rf "$TEMP_DIR"
}

trap cleanup EXIT

# Calculate end time
END_TIME=$(($(date +%s) + DURATION))

# Sequential write/read cycle (simulates G-code streaming)
while [ $(date +%s) -lt $END_TIME ]; do
    # Write 100MB file (simulate G-code loading)
    dd if=/dev/zero of="$TEMP_DIR/testfile-$TIMESTAMP" bs=1M count=100 oflag=direct 2>/dev/null
    
    # Read it back (simulate parsing)
    dd if="$TEMP_DIR/testfile-$TIMESTAMP" of=/dev/null bs=1M 2>/dev/null
    
    # Random small writes (simulate logging)
    for i in {1..10}; do
        dd if=/dev/urandom of="$TEMP_DIR/log-$i" bs=4K count=100 oflag=direct 2>/dev/null
    done
    
    # Cleanup iteration
    rm -f "$TEMP_DIR"/testfile-* "$TEMP_DIR"/log-*
    
    # Small delay to prevent overwhelming the disk
    sleep 0.1
done

echo "[DISK STRESS] Disk stress completed"
