#!/bin/bash
echo "=== ECC MEMORY STRESS TEST ==="
echo ""

if [ ! -d /sys/devices/system/edac/mc ]; then
    echo "❌ No EDAC detected - skipping ECC test"
    echo "   (Either no ECC RAM or EDAC not loaded)"
    exit 0
fi

echo "✅ ECC detected - running memory stress with monitoring"
echo ""

if ! command -v stress-ng &> /dev/null; then
    echo "Installing stress-ng..."
    sudo dnf install -y stress-ng
fi

if ! command -v rasdaemon &> /dev/null; then
    echo "Installing ECC monitoring tools..."
    sudo dnf install -y rasdaemon edac-utils
    sudo systemctl start rasdaemon
fi

echo "=== BASELINE ECC ERROR COUNTS ==="
for mc in /sys/devices/system/edac/mc/mc*; do
    if [ -d "$mc" ]; then
        MC_NAME=$(basename $mc)
        CE_START=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_START=$(cat $mc/ue_count 2>/dev/null || echo 0)
        echo "$MC_NAME: CE=$CE_START, UE=$UE_START"
    fi
done

echo ""
echo "Starting memory stress test (5 minutes)..."
echo ""

stress-ng --vm 2 --vm-bytes 3G --timeout 300s --metrics-brief

echo ""
echo "=== FINAL ECC ERROR COUNTS ==="
for mc in /sys/devices/system/edac/mc/mc*; do
    if [ -d "$mc" ]; then
        MC_NAME=$(basename $mc)
        CE_END=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_END=$(cat $mc/ue_count 2>/dev/null || echo 0)
        
        CE_DELTA=$((CE_END - CE_START))
        UE_DELTA=$((UE_END - UE_START))
        
        echo "$MC_NAME: CE=$CE_END, UE=$UE_END"
        echo "  Errors during test: CE=$CE_DELTA, UE=$UE_DELTA"
        
        echo ""
        if [ "$UE_DELTA" -gt 0 ]; then
            echo "  ❌ FAIL: Uncorrectable errors = BAD RAM!"
        elif [ "$CE_DELTA" -gt 50 ]; then
            echo "  ⚠️  WARNING: Too many correctable errors"
        elif [ "$CE_DELTA" -gt 0 ]; then
            echo "  ✅ PASS: ECC working correctly ($CE_DELTA errors corrected)"
        else
            echo "  ✅ PERFECT: No errors detected"
        fi
    fi
done
