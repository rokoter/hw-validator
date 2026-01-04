#!/bin/bash
echo "=== CPU DETECTION TEST ==="
echo ""

# Basic info
echo "CPU Model:"
lscpu | grep "Model name"

echo ""
echo "Architecture:"
lscpu | grep "Architecture"

echo ""
echo "CPU Cores:"
lscpu | grep "^CPU(s):"
lscpu | grep "Thread"
lscpu | grep "Core"

echo ""
echo "CPU Flags (check for needed features):"
grep -o 'vmx\|svm\|sse4_2\|avx' /proc/cpuinfo | sort -u

echo ""
echo "Current Frequencies:"
cat /proc/cpuinfo | grep "MHz" | head -4

echo ""
echo "Thermal Info:"
sensors 2>/dev/null || echo "Install lm-sensors: sudo dnf install lm_sensors"
