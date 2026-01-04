# 🚀 HP Z240 Validator - Quick Start Guide

**Get your hardware tested in 3 steps!**

---

## ⏱️ Time Required

- **Quick Test:** 30 minutes (essential checks only)
- **Full Test:** 2.5 hours (recommended, includes stress test)
- **Extended Test:** 8+ hours (overnight burn-in)

---

## 📋 Prerequisites

### Hardware
- HP Z240 SFF Workstation (or similar Xeon E3/Core i5/i7 system)
- USB drive (8GB+)
- (Optional) Network cable for remote access

### Software
- Fedora 43 KDE Live USB (recommended)
  - Download: https://fedoraproject.org/kde/download
- Or any modern Linux Live environment

---

## 🎬 Step 1: Prepare Live USB

### On Your Main PC:

**Download Fedora:**
```bash
wget https://download.fedoraproject.org/pub/fedora/linux/releases/43/Workstation/x86_64/iso/Fedora-Workstation-Live-x86_64-43.iso
```

**Create bootable USB:**

**Linux/Mac:**
```bash
# Find your USB device
lsblk

# Flash (replace sdX with your USB device!)
sudo dd if=Fedora-*.iso of=/dev/sdX bs=4M status=progress
sync
```

**Windows:**
- Use [Balena Etcher](https://www.balena.io/etcher/)
- Or [Rufus](https://rufus.ie/)

---

## 🎬 Step 2: Boot & Setup

### Boot Z240 from USB:

1. Insert USB drive
2. Power on
3. Press **F9** (Boot Menu)
4. Select USB drive
5. Boot Fedora Live

### Initial Setup:

```bash
# Open terminal (Konsole)

# Install test dependencies
sudo dnf install -y smartmontools hdparm stress-ng sysbench \
                     lm_sensors dmidecode pciutils \
                     ethtool rasdaemon edac-utils fio

# Download hw-validator
cd ~
git clone https://github.com/rokoter/hw-validator.git
# OR
wget https://github.com/rokoter/hw-validator/releases/latest/download/hw-validator.zip
unzip hw-validator.zip

# Navigate to tool
cd hw-validator/z240-validator
chmod +x *.sh
```

---

## 🎬 Step 3: Run Tests

### Quick Test (30 min):

```bash
# Essential checks only
./01-cpu-check.sh
./02-memory-check.sh
./03-storage-check.sh
./04-network-check.sh
./20-ssd-health.sh       # CRITICAL!
./21-hdd-health.sh       # CRITICAL!
./50-generate-report.sh
```

### Full Test (2.5 hours) - **RECOMMENDED:**

```bash
# Run everything including stress test
./00-run-all-tests.sh

# OR manually:
./01-cpu-check.sh
./02-memory-check.sh
./02b-ecc-stress-test.sh  # If ECC detected
./03-storage-check.sh
./04-network-check.sh
./05-pcie-check.sh
./10-cpu-performance.sh
./11-memory-bandwidth.sh
./12-memory-stress.sh
./20-ssd-health.sh
./21-hdd-health.sh
./22-ssd-performance.sh
./23-hdd-performance.sh
./30-network-setup.sh
./31-network-performance.sh
./40-full-stress.sh       # 60 minutes
./50-generate-report.sh
./51-export-results.sh
```

---

## 📊 Interpret Results

### ✅ ACCEPT if:

```
CPU: All cores detected
Memory: 8GB detected, 0 errors (ECC bonus!)
SSD SMART: PASSED, >80% life remaining
HDD SMART: PASSED, 0 reallocated sectors
Network: Both i350 ports working
Stress Test: 60 min stable, no crashes
Temperatures: All <80°C under load
```

### ❌ REJECT if:

```
SSD/HDD SMART: FAILED
Reallocated sectors: >10
ECC Uncorrectable Errors: >0
System crashes during stress
CPU temp: >95°C
Network card: Not detected or 1 port dead
```

### ⚠️ INVESTIGATE if:

```
SSD wear: <80% (used but might be OK)
HDD hours: >10,000 (old but might be OK)
ECC Correctable: 1-20 (ECC working, good!)
Reallocated: 1-5 (early warning)
```

---

## 🎯 Decision Tree

```
All tests PASSED?
├─ YES → ACCEPT! Save report, proceed with purchase
│
└─ NO → Any CRITICAL failures?
    ├─ YES → REJECT! Walk away or demand replacement
    │
    └─ NO → Minor issues only?
        ├─ YES → NEGOTIATE! Use test results to lower price
        │
        └─ UNSURE → Share report, ask for help:
                    hardware-validator@rokoter.nl
```

---

## 💾 Save Your Results

### Export Everything:

```bash
# Generate report
./50-generate-report.sh

# Export all logs
./51-export-results.sh

# Results saved to:
~/Z240-Test-Results-YYYYMMDD.tar.gz
```

### Transfer to Your PC:

**Via USB:**
```bash
# Copy to USB drive
cp ~/Z240-Test-Results-*.tar.gz /media/usb/
```

**Via Network:**
```bash
# Start simple web server
python3 -m http.server 8000

# On your PC:
# Open browser → http://<Z240-IP>:8000
# Download .tar.gz file
```

**Via Email:**
```bash
# Attach to email (if <25MB)
# Use webmail in browser
```

---

## 🔧 Troubleshooting

### "Permission denied"
```bash
chmod +x *.sh
```

### "Command not found"
```bash
# Install missing package
sudo dnf install -y <package-name>
```

### "No such file or directory"
```bash
# Check you're in right directory
pwd
# Should show: .../hw-validator/z240-validator
```

### "Device busy"
```bash
# Reboot Live USB and try again
sudo reboot
```

### Script hangs
```bash
# Press Ctrl+C to abort
# Check error messages
# Skip problematic test and continue
```

---

## 📞 Get Help

**Found an issue?**
- Check [FAQ](FAQ.md)
- Search [Issues](https://github.com/rokoter/hw-validator/issues)
- Ask in [Discussions](https://github.com/rokoter/hw-validator/discussions)
- Email: hardware-validator@rokoter.nl

**Share your results!**
- Post successful test → Help others
- Found bug → Open issue
- Tested new hardware → Share compatibility

---

## 🎓 Pro Tips

1. **Test BEFORE accepting hardware**
   - Bring Live USB to seller
   - Test on-site
   - Walk away if fails

2. **Document everything**
   - Take photos of BIOS screens
   - Save all test outputs
   - Keep reports for warranty

3. **Network for efficiency**
   - SSH into test system
   - Run tests from your laptop
   - More comfortable than standing

4. **Stress overnight if possible**
   - Boot Live USB
   - Start stress test
   - Let run 8+ hours
   - Ultimate stability check

5. **Compare with known-good**
   - Test your working PC
   - Use as baseline
   - Compare suspect hardware

---

## ✨ Next Steps After Testing

### Hardware Accepted:

1. Save test report (baseline)
2. Install LinuxCNC (or your OS)
3. Re-run tests after install
4. Keep reports for future reference

### Building LinuxCNC Controller:

See main project:
- [LinuxCNC Repository](https://github.com/rokoter/LinuxCNC)
- [EtherCAT Configuration](https://github.com/rokoter/LinuxCNC/tree/main/ethercat)
- [Installer Tools](https://github.com/rokoter/LinuxCNC/tree/main/installer)

---

**Ready? Let's validate some hardware!** 🚀

```bash
cd ~/hw-validator/z240-validator
./00-run-all-tests.sh
```

*Remember: 2 hours of testing beats months of unreliable hardware!* 🛡️
