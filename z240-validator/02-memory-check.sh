#!/bin/bash
echo "=== MEMORY DETECTION TEST ==="
echo ""

echo "Total Memory:"
free -h

echo ""
echo "Memory Details:"
sudo dmidecode --type memory | grep -A 20 "Memory Device" | head -100

echo ""
echo "Memory Slots:"
sudo dmidecode --type memory | grep "Size:" | grep -v "No Module"

echo ""
echo "=== MEMORY TYPE & SPEED ==="
sudo dmidecode -t memory | grep -E "Type:|Speed:|Manufacturer:|Part Number:" | grep -v "Unknown"

echo ""
echo "=== ECC DETECTION ==="
ECC_TYPE=$(sudo dmidecode -t memory | grep "Error Correction" | head -1)
echo "Error Correction Type: $ECC_TYPE"

if [[ "$ECC_TYPE" =~ "ECC" ]] || [[ "$ECC_TYPE" =~ "Single-bit" ]] || [[ "$ECC_TYPE" =~ "Multi-bit" ]]; then
    echo ""
    echo "✅ ECC RAM DETECTED!"
    echo ""
    
    if [ -d /sys/devices/system/edac/mc ]; then
        echo "✅ EDAC loaded - ECC is ACTIVE!"
        echo ""
        
        echo "Memory Controllers & Error Counts:"
        for mc in /sys/devices/system/edac/mc/mc*; do
            if [ -d "$mc" ]; then
                MC_NAME=$(basename $mc)
                echo ""
                echo "  $MC_NAME:"
                
                if [ -f "$mc/ce_count" ]; then
                    CE_COUNT=$(cat $mc/ce_count)
                    echo "    Correctable Errors (CE): $CE_COUNT"
                fi
                
                if [ -f "$mc/ue_count" ]; then
                    UE_COUNT=$(cat $mc/ue_count)
                    echo "    Uncorrectable Errors (UE): $UE_COUNT"
                fi
            fi
        done
        
        echo ""
        echo "NOTE: Error counts should be 0 on fresh system"
        
    else
        echo "⚠️  ECC RAM detected but EDAC not loaded!"
        echo "    Install: sudo dnf install rasdaemon edac-utils"
    fi
    
    echo ""
    echo "=== ECC RECOMMENDATION ==="
    echo "✅ EXCELLENT: Xeon + ECC RAM = Best for 24/7 operation"
    
elif [[ "$ECC_TYPE" =~ "None" ]]; then
    echo ""
    echo "⚠️  NO ECC DETECTED"
    echo "   Error Correction Type: None"
    echo ""
    echo "This means standard non-ECC memory installed"
    echo "Still works fine for LinuxCNC hobby/small shop use"
    
else
    echo "⚠️  Could not determine ECC status"
fi

echo ""
echo "=== MEMORY CONFIGURATION SUMMARY ==="
sudo dmidecode -t memory | awk '
    /Memory Device/,/^$/ {
        if ($1 == "Size:" && $2 != "No") size=$2" "$3
        if ($1 == "Locator:") loc=$2
        if ($1 == "Type:" && $2 != "Unknown") type=$2
        if ($1 == "Speed:" && $2 != "Unknown") speed=$2" "$3
        if ($1 == "Manufacturer:") mfg=$2
    }
    /^$/ {
        if (size != "") {
            printf "  %s: %s %s %s (%s)\n", loc, size, type, speed, mfg
            size=""
        }
    }
'
