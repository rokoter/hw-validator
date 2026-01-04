#!/bin/bash
echo "=== MEMORY STRESS TEST (5 min) ==="
echo ""

if ! command -v stress-ng &> /dev/null; then
    echo "Installing stress-ng..."
    sudo dnf install -y stress-ng
fi

HAS_ECC=0
if [ -d /sys/devices/system/edac/mc ]; then
    echo "✅ ECC detected - will monitor errors during test"
    HAS_ECC=1
    
    for mc in /sys/devices/system/edac/mc/mc*; do
        CE_START=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_START=$(cat $mc/ue_count 2>/dev/null || echo 0)
    done
else
    echo "ℹ️  No ECC - standard memory test only"
fi

echo ""
echo "Stressing all 8GB for 5 minutes..."

stress-ng --vm 2 --vm-bytes 4G --timeout 300s --metrics

STRESS_EXIT=$?

if [ $STRESS_EXIT -eq 0 ]; then
    echo ""
    echo "✅ Memory stress test completed successfully"
else
    echo ""
    echo "❌ Memory stress test FAILED (exit code: $STRESS_EXIT)"
fi

if [ $HAS_ECC -eq 1 ]; then
    echo ""
    echo "=== ECC ERROR CHECK ==="
    for mc in /sys/devices/system/edac/mc/mc*; do
        CE_END=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_END=$(cat $mc/ue_count 2>/dev/null || echo 0)
        
        CE_DELTA=$((CE_END - CE_START))
        UE_DELTA=$((UE_END - UE_START))
        
        echo "Errors during stress test:"
        echo "  Correctable (CE): $CE_DELTA"
        echo "  Uncorrectable (UE): $UE_DELTA"
        
        if [ "$UE_DELTA" -gt 0 ]; then
            echo "  ❌ CRITICAL: Uncorrectable errors!"
        elif [ "$CE_DELTA" -gt 20 ]; then
            echo "  ⚠️  WARNING: High error rate"
        elif [ "$CE_DELTA" -gt 0 ]; then
            echo "  ✅ OK: ECC corrected $CE_DELTA errors"
        else
            echo "  ✅ PERFECT: No errors"
        fi
    done
fi

echo ""
echo "Checking kernel log for memory errors..."
dmesg | grep -i "memory\|ecc\|edac" | tail -20 || echo "No memory errors in dmesg"
