#!/bin/bash
echo "=== PCIe TOPOLOGY TEST ==="
echo ""

lspci -tv

echo ""
echo "=== Detailed PCIe Info ==="
lspci -vv | grep -A 10 "Ethernet" | head -50
