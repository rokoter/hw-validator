# HP Z240 SFF - Complete Hardware Test Protocol
# Voor: Xeon E3-1240v5 + 8GB + 256GB SSD + 500GB HDD + HP i350-T2
# Datum: 2025-01-05
# Auteur: RoKoTer CNC Systems

## 🎯 Test Fase Overzicht

```
FASE 1: Pre-Boot Tests (BIOS)           [10 min]
FASE 2: Hardware Detection (Fedora Live) [5 min]
FASE 3: CPU & Memory Tests              [20 min]
FASE 4: Storage Tests (SSD + HDD)       [30 min]
FASE 5: Network Tests (i350-T2)         [15 min]
FASE 6: Stress & Stability              [60 min]
FASE 7: Results & Rapport               [10 min]
─────────────────────────────────────────────────
TOTAAL: ~2.5 uur (waarvan 1 uur passive stress)
```

---

## 📋 FASE 1: BIOS Tests (Voordat je boot!)

### 1.1 BIOS Access & Versie Check

**Stappen:**
1. Power on → Spam **F10** (HP Setup)
2. Noteer:
   ```
   BIOS Version: _____________
   BIOS Date: ________________
   ```

### 1.2 Hardware Inventory Check

**Main → System Information:**
```
☐ Product Name: HP Z240 SFF Workstation
☐ Serial Number: ________________
☐ UUID: ________________________
☐ Processor: Intel Xeon E3-1240 v5 @ 3.50GHz
☐ Total Memory: 8192 MB (8GB)
☐ SATA Port 0: 256GB SSD (model: ____________)
☐ SATA Port 1: 500GB HDD (model: ____________)
```

### 1.3 CPU Configuration

**Advanced → CPU Configuration:**
```
☐ Hyper-Threading: [Enabled/Disabled] _______
☐ Intel Turbo Boost: [Enabled/Disabled] _____
☐ C-States: [Enabled/Disabled] ______________
☐ SpeedStep: [Enabled/Disabled] _____________
```

**Voor LinuxCNC optimaal:**
- Hyper-Threading: **Disabled** (testen eerst!)
- Turbo Boost: **Disabled**
- C-States: **Disabled**  
- SpeedStep: **Disabled**

**⚠️ Pas dit AAN na latency tests! Eerst stock testen!**

### 1.4 Memory Test (Quick)

**Diagnostics → Memory Test:**
```
☐ Run Quick Memory Test (2 min)
☐ Result: [PASS/FAIL] ___________
```

### 1.5 Storage Detection

**Advanced → SATA Configuration:**
```
☐ SATA Mode: [AHCI/RAID] ____________ (moet AHCI zijn!)
☐ Port 0: ____________________________
☐ Port 1: ____________________________
```

### 1.6 PCIe Slots Check

**Advanced → PCI Configuration:**
```
☐ Slot 18 (x16): [Empty/Populated] ________
☐ Slot 21 (x16@x4): [Empty/Populated] ________
```

**⚠️ IMPORTANT - OPTIMAL SLOT ASSIGNMENT:**
```
For LinuxCNC realtime performance:

✅ Slot 18 (direct CPU): HP i350-T2 NIC
   → Lowest latency for EtherCAT (<1ms critical!)

✅ Slot 21 (via PCH): Quadro P400 GPU  
   → GPU not latency-critical, PCH hop OK

WHY: EtherCAT realtime needs direct CPU connection
     PCH adds ~300ns latency (matters for servo control!)
```

**Check i350-T2:**
```
☐ Intel i350 Ethernet detected? [Y/N] _____
☐ Both ports visible in BIOS? [Y/N] _____
```

**⚠️ Als i350-T2 NIET gezien:** Check seating!

### 1.7 Boot Order

**Boot → Boot Order:**
```
☐ #1: USB Device (voor Fedora Live!)
☐ #2: 256GB SSD
☐ #3: 500GB HDD
```

**Save & Exit!**

---

## 📋 FASE 2: Hardware Detection (Fedora 43 Live USB)

### 2.1 Voorbereiding

**Download & Maak USB:**
```bash
# Download Fedora 43 KDE Live
# https://fedoraproject.org/kde/download

# Flash met:
dd if=Fedora-KDE-Live-x86_64-43.iso of=/dev/sdX bs=4M status=progress
# OF gebruik Balena Etcher / Fedora Media Writer
```

**Boot van USB:**
- Power on → **F9** (Boot Menu) → Select USB

### 2.2 Kernel Boot Check

**Bij GRUB menu → druk 'e' en voeg toe:**
```
# Voor realtime info:
systemd.log_level=debug
```

**Boot en check kernel:**
```bash
# Open terminal (Konsole)
uname -a
# Expect: 6.x.x kernel

dmesg | grep -i error
# Should be minimal/none
```

### 2.3 CPU Detection

**Script: `01-cpu-check.sh`**
```bash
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

# Expected output:
# Model name: Intel(R) Xeon(R) CPU E3-1240 v5 @ 3.50GHz
# CPU(s): 4
# Thread(s) per core: 1 (if HT disabled) or 2 (if enabled)
# Core(s) per socket: 4
```

### 2.4 Memory Detection

**Script: `02-memory-check.sh`**
```bash
#!/bin/bash
echo "=== MEMORY DETECTION TEST ==="
echo ""

echo "Total Memory:"
free -h

echo ""
echo "Memory Details:"
sudo dmidecode --type memory | grep -A 20 "Memory Device"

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
    
    # Check if EDAC kernel module loaded
    if [ -d /sys/devices/system/edac/mc ]; then
        echo "✅ EDAC loaded - ECC is ACTIVE!"
        echo ""
        
        # Show memory controllers
        echo "Memory Controllers & Error Counts:"
        for mc in /sys/devices/system/edac/mc/mc*; do
            if [ -d "$mc" ]; then
                MC_NAME=$(basename $mc)
                echo ""
                echo "  $MC_NAME:"
                
                # Read error counts
                if [ -f "$mc/ce_count" ]; then
                    CE_COUNT=$(cat $mc/ce_count)
                    echo "    Correctable Errors (CE): $CE_COUNT"
                fi
                
                if [ -f "$mc/ue_count" ]; then
                    UE_COUNT=$(cat $mc/ue_count)
                    echo "    Uncorrectable Errors (UE): $UE_COUNT"
                fi
                
                # DIMM labels
                if [ -d "$mc" ]; then
                    for dimm in $mc/dimm*; do
                        if [ -d "$dimm" ]; then
                            DIMM_LABEL=$(cat $dimm/dimm_label 2>/dev/null)
                            DIMM_LOCATION=$(cat $dimm/dimm_location 2>/dev/null)
                            echo "    DIMM: $DIMM_LABEL ($DIMM_LOCATION)"
                        fi
                    done
                fi
            fi
        done
        
        echo ""
        echo "NOTE: Error counts should be 0 on fresh system"
        echo "      Will monitor during stress test"
        
    else
        echo "⚠️  ECC RAM detected but EDAC not loaded!"
        echo "    This might be OK - EDAC loads automatically on ECC systems"
        echo "    Or install: sudo dnf install rasdaemon edac-utils"
    fi
    
    echo ""
    echo "=== ECC RECOMMENDATION ==="
    echo "✅ EXCELLENT: Xeon + ECC RAM = Best for 24/7 operation"
    echo "   Run ECC monitoring during stress test!"
    
elif [[ "$ECC_TYPE" =~ "None" ]]; then
    echo ""
    echo "⚠️  NO ECC DETECTED"
    echo "   Error Correction Type: None"
    echo ""
    echo "This means:"
    echo "  - Standard non-ECC memory installed"
    echo "  - Xeon E3-1240v5 DOES support ECC"
    echo "  - But current RAM modules are non-ECC"
    echo ""
    echo "Impact:"
    echo "  - Still works fine for LinuxCNC"
    echo "  - Slightly higher risk of bit flips (rare)"
    echo "  - Not critical for hobby/small shop"
    echo "  - Consider ECC upgrade for 24/7 production"
    
else
    echo "⚠️  Could not determine ECC status"
    echo "   Check manually in BIOS or dmidecode output"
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

# Expected Z240 with 8GB:
# Total: 8GB
# Type: DDR4
# Speed: 2133 MHz or 2400 MHz
# ECC: Maybe (depends on what seller installed)
# Slots: Usually 2× 4GB or 1× 8GB
```

### 2.4b ECC Stress Test (if ECC detected)

**Script: `02b-ecc-stress-test.sh`**
```bash
#!/bin/bash
echo "=== ECC MEMORY STRESS TEST ==="
echo ""

# Check if ECC is available
if [ ! -d /sys/devices/system/edac/mc ]; then
    echo "❌ No EDAC detected - skipping ECC test"
    echo "   (Either no ECC RAM or EDAC not loaded)"
    exit 0
fi

echo "✅ ECC detected - running memory stress with monitoring"
echo ""

# Install tools if needed
if ! command -v rasdaemon &> /dev/null; then
    echo "Installing ECC monitoring tools..."
    sudo dnf install -y rasdaemon edac-utils
    sudo systemctl start rasdaemon
fi

# Get baseline error counts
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
echo "This will:"
echo "  - Stress 6GB of RAM (leaving 2GB for system)"
echo "  - Write/read patterns to detect errors"
echo "  - Monitor ECC corrections"
echo ""
read -p "Press Enter to start..."

# Create monitoring script
cat > /tmp/ecc-monitor.sh << 'EOF'
#!/bin/bash
while true; do
    clear
    echo "=== ECC ERROR MONITORING (Ctrl+C to stop) ==="
    echo ""
    date
    echo ""
    
    for mc in /sys/devices/system/edac/mc/mc*; do
        if [ -d "$mc" ]; then
            MC_NAME=$(basename $mc)
            CE=$(cat $mc/ce_count 2>/dev/null || echo 0)
            UE=$(cat $mc/ue_count 2>/dev/null || echo 0)
            
            echo "$MC_NAME:"
            echo "  Correctable Errors (CE):   $CE"
            echo "  Uncorrectable Errors (UE): $UE"
            echo ""
            
            # Color warnings
            if [ "$UE" -gt 0 ]; then
                echo "  ⚠️  CRITICAL: Uncorrectable errors detected!"
            elif [ "$CE" -gt 10 ]; then
                echo "  ⚠️  WARNING: High correctable error count"
            elif [ "$CE" -gt 0 ]; then
                echo "  ✅ ECC working (correcting errors)"
            else
                echo "  ✅ No errors detected"
            fi
        fi
    done
    
    sleep 2
done
EOF

chmod +x /tmp/ecc-monitor.sh

# Start monitor in background
gnome-terminal -- /tmp/ecc-monitor.sh 2>/dev/null || \
konsole -e /tmp/ecc-monitor.sh 2>/dev/null || \
xterm -e /tmp/ecc-monitor.sh &

MONITOR_PID=$!

# Run memory stress
echo "Running stress test..."
stress-ng --vm 2 --vm-bytes 3G --vm-method all --timeout 300s --metrics-brief

# Stop monitor
kill $MONITOR_PID 2>/dev/null

# Get final error counts
echo ""
echo "=== FINAL ECC ERROR COUNTS ==="
for mc in /sys/devices/system/edac/mc/mc*; do
    if [ -d "$mc" ]; then
        MC_NAME=$(basename $mc)
        CE_END=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_END=$(cat $mc/ue_count 2>/dev/null || echo 0)
        echo "$MC_NAME: CE=$CE_END, UE=$UE_END"
        
        # Calculate delta
        CE_DELTA=$((CE_END - CE_START))
        UE_DELTA=$((UE_END - UE_START))
        
        echo "  Errors during test: CE=$CE_DELTA, UE=$UE_DELTA"
        
        # Verdict
        echo ""
        if [ "$UE_DELTA" -gt 0 ]; then
            echo "  ❌ FAIL: Uncorrectable errors = BAD RAM!"
            echo "     DO NOT ACCEPT THIS SYSTEM"
        elif [ "$CE_DELTA" -gt 50 ]; then
            echo "  ⚠️  WARNING: Too many correctable errors"
            echo "     Possible failing DIMM - investigate"
        elif [ "$CE_DELTA" -gt 0 ]; then
            echo "  ✅ PASS: ECC working correctly"
            echo "     $CE_DELTA errors corrected successfully"
        else
            echo "  ✅ PERFECT: No errors detected"
        fi
    fi
done

# RAS daemon summary (if available)
if command -v ras-mc-ctl &> /dev/null; then
    echo ""
    echo "=== RAS DAEMON ERROR SUMMARY ==="
    sudo ras-mc-ctl --summary
fi

echo ""
echo "ECC stress test complete!"

# Cleanup
rm -f /tmp/ecc-monitor.sh
```

### 2.5 Storage Detection

**Script: `03-storage-check.sh`**
```bash
#!/bin/bash
echo "=== STORAGE DETECTION TEST ==="
echo ""

echo "Block Devices:"
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL

echo ""
echo "Detailed Disk Info:"
for disk in /dev/sd?; do
  if [ -b "$disk" ]; then
    echo ""
    echo "=== $disk ==="
    sudo hdparm -I "$disk" | grep -E "Model|Serial|LBA|TRIM|SMART"
    echo "SMART Status:"
    sudo smartctl -H "$disk" 2>/dev/null || echo "Install smartmontools"
  fi
done

# Expected output:
# sda: 256GB SSD (Samsung/Intel/Kingston/WD?)
# sdb: 500GB HDD (WD/Seagate/HGST?)
```

### 2.6 Network Detection

**Script: `04-network-check.sh`**
```bash
#!/bin/bash
echo "=== NETWORK DETECTION TEST ==="
echo ""

echo "Network Controllers:"
lspci | grep -i ethernet

echo ""
echo "Network Interfaces:"
ip link show

echo ""
echo "Driver Info:"
for iface in $(ls /sys/class/net/ | grep -v lo); do
  echo ""
  echo "=== $iface ==="
  ethtool -i $iface 2>/dev/null
done

# Expected HP i350-T2 output:
# 02:00.0 Ethernet controller: Intel Corporation I350 Gigabit Network Connection
# 02:00.1 Ethernet controller: Intel Corporation I350 Gigabit Network Connection
# driver: igb
# version: 5.x.x
# firmware-version: x.x.x
```

### 2.7 PCIe Topology

**Script: `05-pcie-check.sh`**
```bash
#!/bin/bash
echo "=== PCIe TOPOLOGY TEST ==="
echo ""

lspci -tv

echo ""
echo "=== Detailed PCIe Info ==="
lspci -vv | grep -A 10 "Ethernet"

# Check:
# - i350-T2 on bus 02 (or similar)
# - LnkCap: Speed 5GT/s (PCIe 2.0), Width x4
# - LnkSta: Speed 5GT/s, Width x4 (should match!)
```

---

## 📋 FASE 3: CPU & Memory Tests

### 3.1 CPU Performance Test

**Install tools:**
```bash
sudo dnf install -y stress-ng sysbench
```

**Script: `10-cpu-performance.sh`**
```bash
#!/bin/bash
echo "=== CPU PERFORMANCE TEST ==="
echo ""

# Single-thread performance
echo "Single-thread test (10 sec):"
sysbench cpu --threads=1 --time=10 run

echo ""
echo "Multi-thread test (10 sec):"
sysbench cpu --threads=4 --time=10 run

# Expected:
# Events per second: ~1500-2000 (single)
# Events per second: ~6000-8000 (multi)

echo ""
echo "Prime number calculation:"
sysbench cpu --cpu-max-prime=20000 --threads=4 run
```

### 3.2 Memory Bandwidth Test

**Script: `11-memory-bandwidth.sh`**
```bash
#!/bin/bash
echo "=== MEMORY BANDWIDTH TEST ==="
echo ""

sysbench memory --memory-block-size=1M --memory-total-size=10G run

# Expected:
# Operations: ~15000-20000 ops/sec
# Bandwidth: ~15-20 GB/sec
```

### 3.3 Memory Stress Test (Memtest86+ Alternative)

**Script: `12-memory-stress.sh`**
```bash
#!/bin/bash
echo "=== MEMORY STRESS TEST (5 min) ==="
echo ""

# Check if ECC available
HAS_ECC=0
if [ -d /sys/devices/system/edac/mc ]; then
    echo "✅ ECC detected - will monitor errors during test"
    HAS_ECC=1
    
    # Get baseline
    for mc in /sys/devices/system/edac/mc/mc*; do
        CE_START=$(cat $mc/ce_count 2>/dev/null || echo 0)
        UE_START=$(cat $mc/ue_count 2>/dev/null || echo 0)
    done
else
    echo "ℹ️  No ECC - standard memory test only"
fi

echo ""
echo "Stressing all 8GB for 5 minutes..."

# Stress all memory
stress-ng --vm 2 --vm-bytes 4G --timeout 300s --metrics

# Check results
STRESS_EXIT=$?

if [ $STRESS_EXIT -eq 0 ]; then
    echo ""
    echo "✅ Memory stress test completed successfully"
else
    echo ""
    echo "❌ Memory stress test FAILED (exit code: $STRESS_EXIT)"
    echo "   Possible hardware issue!"
fi

# ECC check if available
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

# Watch for kernel messages
echo ""
echo "Checking kernel log for memory errors..."
dmesg | grep -i "memory\|ecc\|edac" | tail -20

# Should complete without errors
# Watch for:
# - kernel panics
# - random freezes
# - dmesg errors
# - ECC uncorrectable errors
```

---

## 📋 FASE 4: Storage Tests (SSD + HDD)

### 4.1 Install Storage Test Tools

```bash
sudo dnf install -y smartmontools hdparm fio nvme-cli
```

### 4.2 SSD Health Check

**Script: `20-ssd-health.sh`**
```bash
#!/bin/bash
echo "=== SSD HEALTH CHECK ==="

SSD="/dev/sda"  # Adjust if needed

echo ""
echo "SMART Overall Health:"
sudo smartctl -H $SSD

echo ""
echo "SMART Attributes:"
sudo smartctl -A $SSD

echo ""
echo "Power On Hours:"
sudo smartctl -A $SSD | grep "Power_On_Hours"

echo ""
echo "Total Writes (TBW):"
sudo smartctl -A $SSD | grep -i "total.*writ"

echo ""
echo "Wear Leveling / Life Left:"
sudo smartctl -A $SSD | grep -i "wear\|life\|remaining"

echo ""
echo "Reallocated Sectors (should be 0):"
sudo smartctl -A $SSD | grep "Reallocated"

echo ""
echo "SSD Temperature:"
sudo smartctl -A $SSD | grep "Temperature"

# Save to file
sudo smartctl -x $SSD > ~/ssd-smart-report.txt
echo "Full report saved to ~/ssd-smart-report.txt"
```

**Interpretatie:**
```
GOOD SSD:
- Health: PASSED
- Power on hours: <5000 (gebruikt)
- Wear level: >90% remaining
- Reallocated: 0
- Temp: <45°C

CONCERNRIJK:
- Health: FAILED (DO NOT BUY!)
- Power on hours: >20,000
- Wear level: <50% remaining
- Reallocated: >10 sectors
- Temp: >60°C
```

### 4.3 HDD Health Check

**Script: `21-hdd-health.sh`**
```bash
#!/bin/bash
echo "=== HDD HEALTH CHECK ==="

HDD="/dev/sdb"  # Adjust if needed

echo ""
echo "SMART Overall Health:"
sudo smartctl -H $HDD

echo ""
echo "SMART Attributes:"
sudo smartctl -A $HDD

echo ""
echo "Power On Hours:"
sudo smartctl -A $HDD | grep "Power_On_Hours"

echo ""
echo "Start/Stop Count:"
sudo smartctl -A $HDD | grep "Start_Stop"

echo ""
echo "Reallocated Sectors (should be 0):"
sudo smartctl -A $HDD | grep "Reallocated"

echo ""
echo "Current Pending Sectors (should be 0):"
sudo smartctl -A $HDD | grep "Current_Pending"

echo ""
echo "Offline Uncorrectable (should be 0):"
sudo smartctl -A $HDD | grep "Offline_Uncorrectable"

echo ""
echo "Spin Retry Count (should be 0):"
sudo smartctl -A $HDD | grep "Spin_Retry"

echo ""
echo "HDD Temperature:"
sudo smartctl -A $HDD | grep "Temperature"

# Save to file
sudo smartctl -x $HDD > ~/hdd-smart-report.txt
echo "Full report saved to ~/hdd-smart-report.txt"
```

**Interpretatie:**
```
GOOD HDD:
- Health: PASSED
- Power on hours: <10,000
- Reallocated: 0
- Pending sectors: 0
- Temp: <40°C

CONCERNRIJK:
- Health: FAILED
- Power on hours: >40,000
- Reallocated: >5
- Pending: >0 (DATA LOSS RISK!)
- Temp: >50°C
```

### 4.4 SSD Performance Test

**Script: `22-ssd-performance.sh`**
```bash
#!/bin/bash
echo "=== SSD PERFORMANCE TEST ==="

SSD="/dev/sda"

echo ""
echo "Sequential Read (hdparm):"
sudo hdparm -t $SSD

echo ""
echo "Cached Read:"
sudo hdparm -T $SSD

echo ""
echo "FIO Sequential Read/Write Test (5 min):"
# Create temp file on SSD (if mounted)
mkdir -p /tmp/ssd-test

# Sequential read
sudo fio --name=seq-read \
  --filename=/tmp/ssd-test/testfile \
  --rw=read \
  --bs=1M \
  --size=2G \
  --numjobs=1 \
  --time_based \
  --runtime=60 \
  --group_reporting

# Sequential write
sudo fio --name=seq-write \
  --filename=/tmp/ssd-test/testfile \
  --rw=write \
  --bs=1M \
  --size=2G \
  --numjobs=1 \
  --time_based \
  --runtime=60 \
  --group_reporting

# Random 4K read (IOPS test)
sudo fio --name=rand-read-4k \
  --filename=/tmp/ssd-test/testfile \
  --rw=randread \
  --bs=4k \
  --size=1G \
  --numjobs=4 \
  --time_based \
  --runtime=60 \
  --group_reporting

# Cleanup
rm -rf /tmp/ssd-test

# Expected SATA SSD:
# Sequential Read: 450-550 MB/s
# Sequential Write: 400-500 MB/s
# Random 4K Read: 50,000-90,000 IOPS
```

### 4.5 HDD Performance Test

**Script: `23-hdd-performance.sh`**
```bash
#!/bin/bash
echo "=== HDD PERFORMANCE TEST ==="

HDD="/dev/sdb"

echo ""
echo "Sequential Read:"
sudo hdparm -t $HDD

# Expected:
# 100-150 MB/s for 7200 RPM
# 80-120 MB/s for 5400 RPM
```

---

## 📋 FASE 5: Network Tests (i350-T2)

### 5.1 Network Interface Setup

**Script: `30-network-setup.sh`**
```bash
#!/bin/bash
echo "=== NETWORK INTERFACE SETUP ==="

# Get interface names (usually enp2s0f0, enp2s0f1 for i350)
echo "Detected interfaces:"
ip link show | grep -E "enp.*:" | awk '{print $2}'

# Set IPs (adjust interface names!)
PORT1="enp2s0f0"  # EtherCAT port
PORT2="enp2s0f1"  # Mesa port

echo ""
echo "Setting up $PORT1 (EtherCAT test):"
sudo ip addr add 192.168.1.100/24 dev $PORT1
sudo ip link set $PORT1 up
ip addr show $PORT1

echo ""
echo "Setting up $PORT2 (Mesa test):"
sudo ip addr add 192.168.2.100/24 dev $PORT2
sudo ip link set $PORT2 up
ip addr show $PORT2
```

### 5.2 Network Performance Test

**Script: `31-network-performance.sh`**
```bash
#!/bin/bash
echo "=== NETWORK PERFORMANCE TEST ==="

PORT1="enp2s0f0"
PORT2="enp2s0f1"

# Install iperf3
sudo dnf install -y iperf3

echo ""
echo "Link Speed & Duplex:"
ethtool $PORT1 | grep -E "Speed|Duplex"
ethtool $PORT2 | grep -E "Speed|Duplex"

# Should show:
# Speed: 1000Mb/s
# Duplex: Full

echo ""
echo "Driver & Firmware:"
ethtool -i $PORT1
ethtool -i $PORT2

echo ""
echo "Statistics (check for errors):"
ethtool -S $PORT1 | grep -E "error|drop|collision" | grep -v ": 0"
ethtool -S $PORT2 | grep -E "error|drop|collision" | grep -v ": 0"

# Should be empty (no errors!)

echo ""
echo "Ring Buffer Settings:"
ethtool -g $PORT1
ethtool -g $PORT2

# Loopback test (need 2nd PC or loopback cable)
echo ""
echo "For bandwidth test, you need:"
echo "- Loopback cable (connect port to itself)"
echo "- OR second PC on same network"
echo ""
echo "If available, run on second PC:"
echo "  iperf3 -s"
echo ""
echo "Then here:"
echo "  iperf3 -c <SERVER_IP> -t 30"
```

### 5.3 Network Latency Test (Important for EtherCAT!)

**Script: `32-network-latency.sh`**
```bash
#!/bin/bash
echo "=== NETWORK LATENCY TEST ==="

PORT1="enp2s0f0"

# Need another device to ping
# For now, test local latency

echo "Interface statistics:"
ip -s link show $PORT1

echo ""
echo "Interrupt affinity:"
cat /proc/interrupts | grep -i "$PORT1\|i350"

echo ""
echo "For EtherCAT latency test:"
echo "You need EtherCAT devices connected!"
echo "Later: ethercat master (will show jitter)"
```

---

## 📋 FASE 6: Stress & Stability Tests

### 6.1 System-Wide Stress Test

**Script: `40-full-stress.sh`**
```bash
#!/bin/bash
echo "=== FULL SYSTEM STRESS TEST (60 min) ==="
echo "This will stress CPU, Memory, and Disk simultaneously"
echo "Watch for:"
echo "- System freezes"
echo "- Kernel panics"
echo "- Temperature warnings"
echo "- Throttling"
echo ""
read -p "Press Enter to start 60-minute stress test..."

# Log file
LOG="~/stress-test-$(date +%Y%m%d-%H%M%S).log"

# Monitor in background
(
  while true; do
    date >> $LOG
    sensors >> $LOG 2>&1
    cat /proc/loadavg >> $LOG
    sleep 60
  done
) &
MONITOR_PID=$!

# Stress test
stress-ng \
  --cpu 4 \
  --vm 2 \
  --vm-bytes 3G \
  --io 2 \
  --hdd 1 \
  --timeout 3600s \
  --metrics-brief \
  | tee -a $LOG

# Stop monitor
kill $MONITOR_PID

echo ""
echo "Stress test complete!"
echo "Log saved to: $LOG"
echo ""
echo "Check for:"
grep -i "error\|fail\|throttle" $LOG || echo "No errors found!"
```

### 6.2 Temperature Monitoring

**Script: `41-temperature-monitor.sh`**
```bash
#!/bin/bash
echo "=== TEMPERATURE MONITORING ==="

# Install sensors
sudo dnf install -y lm_sensors
sudo sensors-detect --auto

echo ""
echo "Current temperatures:"
sensors

echo ""
echo "CPU Package Temperature:"
sensors | grep -i "package\|core"

echo ""
echo "Monitor continuously (Ctrl+C to stop):"
watch -n 2 sensors

# GOOD temps under load:
# CPU: <80°C
# SSD: <60°C
# HDD: <50°C

# THROTTLE temps:
# CPU: >95°C (will throttle!)
# SSD: >70°C (will slow down)
```

---

## 📋 FASE 7: Results & Report

### 7.1 Generate Summary Report

**Script: `50-generate-report.sh`**
```bash
#!/bin/bash
echo "=== GENERATING HARDWARE TEST REPORT ==="

REPORT="~/HP-Z240-Test-Report-$(date +%Y%m%d).txt"

cat > $REPORT << 'EOF'
╔══════════════════════════════════════════════════════════════╗
║          HP Z240 SFF HARDWARE TEST REPORT                    ║
╚══════════════════════════════════════════════════════════════╝

Test Date: $(date)
Tester: RoKoTer
Purpose: LinuxCNC CNC Machine Controller

───────────────────────────────────────────────────────────────
SECTION 1: SYSTEM INFORMATION
───────────────────────────────────────────────────────────────
EOF

echo "" >> $REPORT
uname -a >> $REPORT
echo "" >> $REPORT
sudo dmidecode -t system >> $REPORT

cat >> $REPORT << 'EOF'

───────────────────────────────────────────────────────────────
SECTION 2: CPU
───────────────────────────────────────────────────────────────
EOF

lscpu >> $REPORT

cat >> $REPORT << 'EOF'

───────────────────────────────────────────────────────────────
SECTION 3: MEMORY
───────────────────────────────────────────────────────────────
EOF

free -h >> $REPORT
echo "" >> $REPORT
sudo dmidecode -t memory | grep -A 5 "Memory Device" >> $REPORT

cat >> $REPORT << 'EOF'

───────────────────────────────────────────────────────────────
SECTION 4: STORAGE
───────────────────────────────────────────────────────────────
EOF

lsblk -o NAME,SIZE,TYPE,MODEL >> $REPORT
echo "" >> $REPORT
echo "=== SSD SMART ===" >> $REPORT
sudo smartctl -H /dev/sda >> $REPORT
echo "" >> $REPORT
echo "=== HDD SMART ===" >> $REPORT
sudo smartctl -H /dev/sdb >> $REPORT

cat >> $REPORT << 'EOF'

───────────────────────────────────────────────────────────────
SECTION 5: NETWORK
───────────────────────────────────────────────────────────────
EOF

lspci | grep -i ethernet >> $REPORT
echo "" >> $REPORT
ip link show >> $REPORT

cat >> $REPORT << 'EOF'

───────────────────────────────────────────────────────────────
SECTION 6: TEST RESULTS SUMMARY
───────────────────────────────────────────────────────────────

☐ BIOS: Version ________ Date ________
☐ CPU: All cores detected [ PASS / FAIL ]
☐ Memory: 8GB detected [ PASS / FAIL ]
☐ Memory Test: No errors [ PASS / FAIL ]
☐ SSD: 256GB detected [ PASS / FAIL ]
☐ SSD SMART: Healthy [ PASS / FAIL ]
☐ SSD Performance: >400 MB/s [ PASS / FAIL ]
☐ HDD: 500GB detected [ PASS / FAIL ]
☐ HDD SMART: Healthy [ PASS / FAIL ]
☐ Network: i350-T2 detected [ PASS / FAIL ]
☐ Network: Both ports functional [ PASS / FAIL ]
☐ Stress Test: 60 min stable [ PASS / FAIL ]
☐ Temperatures: All <80°C [ PASS / FAIL ]

───────────────────────────────────────────────────────────────
CONCERNS / ISSUES:
───────────────────────────────────────────────────────────────

(Write any problems here)

───────────────────────────────────────────────────────────────
OVERALL VERDICT: [ ACCEPT / REJECT / NEEDS ATTENTION ]
───────────────────────────────────────────────────────────────

Notes:


───────────────────────────────────────────────────────────────
NEXT STEPS:
───────────────────────────────────────────────────────────────

☐ Install LinuxCNC (if hardware PASS)
☐ Configure BIOS for realtime (disable HT, C-states, turbo)
☐ Setup SSD + HDD backup system
☐ Install Mesa 7i96S drivers
☐ Configure EtherCAT
☐ Run latency test

EOF

echo "Report generated: $REPORT"
cat $REPORT
```

### 7.2 Export All Test Results

**Script: `51-export-results.sh`**
```bash
#!/bin/bash
echo "=== EXPORTING ALL TEST RESULTS ==="

EXPORT_DIR="~/Z240-Test-Results-$(date +%Y%m%d)"
mkdir -p $EXPORT_DIR

# Copy all logs
cp ~/*.txt $EXPORT_DIR/ 2>/dev/null
cp ~/*.log $EXPORT_DIR/ 2>/dev/null

# System info
sudo dmidecode > $EXPORT_DIR/dmidecode-full.txt
lspci -vv > $EXPORT_DIR/lspci-full.txt
lsusb -v > $EXPORT_DIR/lsusb-full.txt
dmesg > $EXPORT_DIR/dmesg.txt

# Compress
tar -czf ~/Z240-Test-Results-$(date +%Y%m%d).tar.gz $EXPORT_DIR/

echo ""
echo "Results exported to:"
echo "  ~/Z240-Test-Results-$(date +%Y%m%d).tar.gz"
echo ""
echo "Transfer this to your main PC for archival!"
```

---

## 📝 QUICK START CHECKLIST

### Dag van Ontvangst:

```bash
# 1. Boot in BIOS (F10)
☐ Check hardware inventory
☐ Check BIOS version
☐ Run quick memory test
☐ Note serial number
☐ Save & exit

# 2. Boot Fedora 43 Live USB
☐ Open terminal
☐ Clone test scripts:
   wget https://... (je uploadt dit later)
   # OF type scripts over

# 3. Run test scripts in order:
☐ 01-cpu-check.sh
☐ 02-memory-check.sh
☐ 02b-ecc-stress-test.sh  ← IF ECC detected!
☐ 03-storage-check.sh
☐ 04-network-check.sh
☐ 05-pcie-check.sh

# 4. Performance tests:
☐ 10-cpu-performance.sh
☐ 11-memory-bandwidth.sh
☐ 12-memory-stress.sh

# 5. Storage health:
☐ 20-ssd-health.sh        ← BELANGRIJKST!
☐ 21-hdd-health.sh        ← BELANGRIJKST!
☐ 22-ssd-performance.sh
☐ 23-hdd-performance.sh

# 6. Network:
☐ 30-network-setup.sh
☐ 31-network-performance.sh

# 7. Stress test (lunch break!):
☐ 40-full-stress.sh       ← 60 minutes
☐ 41-temperature-monitor.sh

# 8. Generate report:
☐ 50-generate-report.sh
☐ 51-export-results.sh

# 9. Decision:
☐ ACCEPT → Install LinuxCNC
☐ REJECT → Return to seller
☐ NEEDS ATTENTION → Contact seller
```

---

## 🚨 RED FLAGS - DO NOT ACCEPT IF:

```
CRITICAL ISSUES:
❌ SSD SMART: FAILED
❌ HDD SMART: FAILED  
❌ Reallocated sectors > 10
❌ Current pending sectors > 0
❌ Memory errors during stress test
❌ ECC Uncorrectable Errors > 0  ← NEW!
❌ System crashes during stress test
❌ CPU temperature > 95°C under load
❌ i350-T2 not detected
❌ Only 1 network port working

ACCEPTABLE (maar monitor):
⚠️ SSD wear level < 80% (gebruikt, maar OK)
⚠️ HDD power on hours > 10,000 (gebruikt)
⚠️ CPU temperature 85-95°C (improve cooling later)
⚠️ Reallocated sectors 1-5 (early warning)
⚠️ ECC Correctable Errors 1-20 (ECC working!)  ← NEW!
⚠️ No ECC RAM (non-ECC works, just not ideal)  ← NEW!

EXCELLENT (bonus):
✅ ECC RAM detected and working
✅ 0 ECC errors during stress test
✅ Low power-on hours (<5000)
✅ All temps < 70°C under load
```

---

## 💾 SAVE THIS FILE AS:

```
HP-Z240-Test-Protocol.md
```

**En print/bookmark voor snelle reference tijdens testen!**

---

## 🎯 ESTIMATED TIMELINE:

```
BIOS Tests:          10 min
Hardware Detection:   5 min
Performance Tests:   20 min
Storage Tests:       30 min
Network Tests:       15 min
Stress Test:         60 min (passive - grab coffee!)
Report Generation:   10 min
─────────────────────────
TOTAL:              ~2.5 hours

Realistically: 3 hours (met breaks)
```

---

## 📞 CONTACT INFO:

```
Bij vragen tijdens testen:
- Screenshot maken van errors
- dmesg output opslaan
- SMART report kopiëren
- Dan hier uploaden!
```

**SUCCES MET TESTEN!** 🚀
