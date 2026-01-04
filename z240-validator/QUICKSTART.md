# 🚀 HP Z240 Validator - Quick Start Guide

## ⏱️ Time Required
- **Quick Test:** 30 minutes
- **Full Test:** 2.5 hours (recommended)

## 📋 Prerequisites
- Fedora 43 Live USB (or similar Linux)
- Required packages:
```bash
sudo dnf install -y smartmontools hdparm stress-ng sysbench \
                     lm_sensors dmidecode pciutils ethtool \
                     rasdaemon edac-utils fio
```

## 🚀 Quick Start

### Option 1: Run All Tests (Recommended)
```bash
cd z240-validator
chmod +x *.sh
./00-run-all-tests.sh
```

### Option 2: Individual Tests
```bash
# Hardware detection
./01-cpu-check.sh
./02-memory-check.sh
./03-storage-check.sh

# CRITICAL: Storage health
./20-ssd-health.sh
./21-hdd-health.sh

# Performance
./10-cpu-performance.sh
./11-memory-bandwidth.sh

# Stress test (60 min)
./40-full-stress.sh

# Generate report
./50-generate-report.sh
```

## ✅ Accept/Reject Criteria

### ✅ ACCEPT if:
- All SMART tests PASSED
- 0 ECC uncorrectable errors
- Stress test stable
- Temps <80°C

### ❌ REJECT if:
- SMART FAILED
- Uncorrectable ECC errors
- System crashes
- Reallocated sectors >10

## 📞 Help
See README.md for complete documentation
