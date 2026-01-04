#!/bin/bash
echo "=== TEMPERATURE MONITORING ==="

if ! command -v sensors &> /dev/null; then
    echo "Installing lm-sensors..."
    sudo dnf install -y lm_sensors
    sudo sensors-detect --auto
fi

echo ""
echo "Current temperatures:"
sensors

echo ""
echo "CPU Package Temperature:"
sensors | grep -i "package\|core"

echo ""
echo "GOOD temps under load:"
echo "  CPU: <80°C"
echo "  SSD: <60°C"
echo "  HDD: <50°C"
