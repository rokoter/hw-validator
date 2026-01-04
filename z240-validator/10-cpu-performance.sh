#!/bin/bash
echo "=== CPU PERFORMANCE TEST ==="
echo ""

if ! command -v sysbench &> /dev/null; then
    echo "Installing sysbench..."
    sudo dnf install -y sysbench
fi

echo "Single-thread test (10 sec):"
sysbench cpu --threads=1 --time=10 run

echo ""
echo "Multi-thread test (10 sec):"
sysbench cpu --threads=4 --time=10 run

echo ""
echo "Prime number calculation:"
sysbench cpu --cpu-max-prime=20000 --threads=4 run
