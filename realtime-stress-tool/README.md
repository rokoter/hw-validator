# 🔧 Realtime Stress Tool

**Interactive stress testing tool for LinuxCNC latency validation**

> Part of the [Hardware Validator](https://github.com/rokoter/hw-validator) toolkit

---

## 📚 What is This?

The **Realtime Stress Tool** generates realistic system load during LinuxCNC latency testing to accurately measure worst-case latency performance. It simulates the actual workload of a running CNC machine:

- ✅ **CPU Load** - Multi-threaded servo calculations
- ✅ **Disk I/O** - G-code streaming and logging
- ✅ **Network Traffic** - EtherCAT/Modbus communication simulation
- ✅ **Optimization Checks** - Verifies realtime system configuration

---

## 🎯 Why Use This?

**Problem:** Running `latencyhistogram` on an idle system gives unrealistic results. Real CNC machines run under load!

**Solution:** This tool generates realistic load that mimics:
- G-code file parsing and streaming
- Servo control loop calculations (1kHz - 10kHz)
- EtherCAT network traffic
- File logging and I/O operations
- GUI updates

**Result:** Accurate worst-case latency measurements that reflect real-world CNC operation.

---

## 🚀 Quick Start

### Installation

```bash
# Clone repository
git clone https://github.com/rokoter/hw-validator.git
cd hw-validator/realtime-stress-tool

# Make executable
chmod +x realtime-stress.sh
chmod +x lib/*.sh

# Install dependencies (if needed)
sudo dnf install -y stress-ng bc   # Fedora
# or
sudo apt install -y stress-ng bc   # Debian/Ubuntu
```

### Basic Usage

```bash
# Run interactive menu
./realtime-stress.sh
```

**Recommended Workflow:**

1. **Terminal 1:** Start LinuxCNC latency test
   ```bash
   latencyhistogram
   ```

2. **Terminal 2:** Run this stress tool
   ```bash
   cd realtime-stress-tool
   ./realtime-stress.sh
   # Select option [1] first - Check optimizations!
   # Then option [2] - Standard profile
   ```

3. **Observe:** Watch latency numbers in Terminal 1

4. **Evaluate:** 
   - Servo thread jitter <10,000 ns = Excellent
   - Servo thread jitter <50,000 ns = Good
   - Servo thread jitter >100,000 ns = Poor (optimize system!)

---

## 📋 Features

### 1. Realtime Optimization Checker

Verifies your system is optimized for realtime:

- ✅ PREEMPT_RT kernel detection
- ✅ CPU isolation configuration
- ✅ Hyper-Threading status
- ✅ CPU governor settings
- ✅ IRQ balance status
- ✅ Swappiness configuration
- ✅ Transparent Huge Pages
- ✅ User group membership
- ✅ Realtime limits

**Plus:** Offers to download and run your [optimize-realtime.sh](https://github.com/rokoter/LinuxCNC/blob/feature-installer/installer/modules/optimize-realtime.sh) script!

### 2. Stress Test Profiles

**Standard Profile (5 minutes):**
- 4 CPU threads
- Disk I/O enabled
- Network stress enabled
- Typical CNC machine load

**EtherCAT Heavy (10 minutes):**
- 4 CPU threads
- Heavy disk I/O
- High network traffic
- Simulates multi-axis servo system

**Minimal (2 minutes):**
- 2 CPU threads only
- No disk/network
- Baseline test

### 3. Custom Stress Test

Configure your own:
- Duration (seconds)
- CPU threads (0 to max)
- Disk I/O (yes/no)
- Network stress (yes/no)

### 4. Results Tracking

- Auto-saves test logs
- View previous results
- Track latency improvements over time

---

## 🔧 Load Generation Details

### CPU Stress
- Uses `stress-ng --cpu` with configurable threads
- Simulates servo control loop calculations
- Targets all CPU cores (or subset with isolation)

### Disk I/O Stress
- Sequential writes (100MB chunks) - simulates G-code loading
- Sequential reads - simulates parsing
- Random small writes (4KB) - simulates logging
- Continuous cycles for test duration

### Network Stress
- Ping flood to localhost
- ~1000 packets/second (simulates 1kHz EtherCAT cycle)
- Optional UDP traffic (simulates Modbus)
- Minimal network overhead

---

## 📊 Interpreting Results

### Good Latency Numbers

| Metric | Excellent | Good | Acceptable | Poor |
|--------|-----------|------|------------|------|
| Servo Thread Jitter | <5µs | <10µs | <50µs | >100µs |
| Base Thread Jitter | <10µs | <25µs | <100µs | >200µs |

### What Affects Latency?

**Hardware:**
- ✅ CPU with less cores often better (less context switching)
- ✅ Disable Hyper-Threading
- ✅ Disable Turbo Boost
- ✅ ECC memory (more stable)

**Software:**
- ✅ PREEMPT_RT kernel (critical!)
- ✅ CPU isolation (`isolcpus=`)
- ✅ Disable IRQ balance
- ✅ Performance CPU governor

**BIOS:**
- ✅ Disable C-States
- ✅ Disable SpeedStep
- ✅ Disable power management

---

## 🎓 Usage Examples

### Example 1: Pre-Purchase Hardware Test

```bash
# Testing refurbished workstation before buying

# 1. Boot from Live USB with PREEMPT_RT kernel
# 2. Run latency test
latencyhistogram &

# 3. Run stress test
./realtime-stress.sh
# Select [2] Standard profile

# 4. Evaluate:
# - Jitter <50µs → BUY
# - Jitter >100µs → REJECT or negotiate lower price
```

### Example 2: System Optimization Validation

```bash
# After running optimize-realtime.sh, verify improvements

# Before optimization:
./realtime-stress.sh
# Option [1] - Check optimizations
# Note warnings

# Apply optimizations
# (run optimize-realtime.sh)

# After optimization:
./realtime-stress.sh  
# Option [1] - Check optimizations again
# Should show improvements!

# Option [2] - Run stress test
# Compare latency numbers (should be lower)
```

### Example 3: Different CPU Isolation Strategies

```bash
# Test 1: No isolation
# Run standard profile, note latency

# Test 2: Isolate 2 cores
# Edit GRUB: isolcpus=2,3
# Reboot
# Run standard profile, compare

# Test 3: Isolate different cores
# Edit GRUB: isolcpus=0,1
# Reboot
# Run standard profile, compare

# Find optimal configuration!
```

---

## 🛠️ Dependencies

**Required:**
- `stress-ng` - CPU/memory stress testing
- `bc` - Calculations
- `bash` 4.0+

**Optional:**
- `nc` (netcat) - Enhanced network stress
- `iperf3` - Advanced network testing (future)

**Auto-Install:**
The tool will offer to install missing dependencies on first run.

---

## 📂 File Structure

```
realtime-stress-tool/
├── realtime-stress.sh           # Main interactive script
├── lib/
│   ├── optimization-checker.sh  # RT optimization checker
│   ├── disk-stress.sh           # Disk I/O generator
│   └── network-stress.sh        # Network packet generator
├── profiles/
│   ├── linuxcnc-standard.conf   # Standard CNC load
│   ├── ethercat-heavy.conf      # Heavy EtherCAT simulation
│   └── minimal.conf             # Minimal baseline
├── results/
│   └── (auto-generated logs)
└── README.md                    # This file
```

---

## 🤝 Integration with LinuxCNC

### Works With:
- ✅ `latencyhistogram` (recommended)
- ✅ `latency-test` (legacy)
- ✅ `latency-plot`

### Typical Workflow:

```bash
# Terminal 1: LinuxCNC latency test
latencyhistogram

# Terminal 2: Stress tool
cd realtime-stress-tool
./realtime-stress.sh

# Terminal 3 (optional): System monitoring
htop  # or iotop, nethogs, etc.
```

---

## 🔗 Related Tools

**From hw-validator repository:**
- [z240-validator](../z240-validator/) - Complete HP Z240 hardware validation

**From LinuxCNC repository:**
- [optimize-realtime.sh](https://github.com/rokoter/LinuxCNC/blob/feature-installer/installer/modules/optimize-realtime.sh) - System optimization script

**LinuxCNC Resources:**
- [Latency Testing Guide](https://wiki.linuxcnc.org/cgi-bin/wiki.pl?Latency-Test)
- [Realtime Setup](https://wiki.linuxcnc.org/cgi-bin/wiki.pl?RealTime)

---

## 📜 License

MIT License - See [LICENSE](../LICENSE)

---

## 🙏 Credits

**Author:** RoKoTer  
**Inspired by:** Real-world LinuxCNC latency testing challenges  
**Integration:** Works with RoKoTer's [optimize-realtime.sh](https://github.com/rokoter/LinuxCNC/blob/feature-installer/installer/modules/optimize-realtime.sh)

---

## 🐛 Known Limitations

- Network stress uses localhost ping (safe but not realistic network load)
- Disk stress uses tmpfs when possible (fast but not realistic disk latency)
- Graphics load not simulated (future enhancement)
- No GPU stress testing (yet)

---

## 🗺️ Roadmap

### v1.1 (Planned)
- [ ] Wrapper script (auto-start latencyhistogram)
- [ ] Graphics stress (OpenGL load)
- [ ] Real network stress (requires 2nd PC)
- [ ] Profile customization UI

### v1.2 (Future)
- [ ] Automated report comparison
- [ ] Integration with z240-validator
- [ ] Web-based results viewer
- [ ] Historical trending

---

## 📞 Support

- **Issues:** [GitHub Issues](https://github.com/rokoter/hw-validator/issues)
- **Discussions:** [GitHub Discussions](https://github.com/rokoter/hw-validator/discussions)
- **LinuxCNC Forum:** Tag @RoKoTer

---

**Happy latency testing!** 🚀

*Remember: Good latency numbers today prevent missed steps tomorrow!* 🛡️
