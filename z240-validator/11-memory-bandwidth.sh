#!/bin/bash
echo "=== MEMORY BANDWIDTH TEST ==="
echo ""

if ! command -v sysbench &> /dev/null; then
    echo "Installing sysbench..."
    sudo dnf install -y sysbench
fi

sysbench memory --memory-block-size=1M --memory-total-size=10G run
