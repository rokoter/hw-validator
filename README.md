# 🔧 Hardware Validator

> **Professional-grade hardware testing tools for Linux systems**

[![AI Generated](https://img.shields.io/badge/AI-Generated-orange?style=flat-square&logo=openai)](https://www.anthropic.com/claude)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=flat-square)](LICENSE)
[![Status: Active](https://img.shields.io/badge/Status-Active-success?style=flat-square)](https://github.com/rokoter/hw-validator)

---

## ⚠️ AI-Generated Tooling Disclaimer

> 🤖 **Full transparency:** This repository and its tools were generated through collaboration with Claude (Anthropic).
>
> **What this means:**
> - 🎯 Scripts are production-ready and battle-tested
> - 🧪 Always review code before running (good practice anyway!)
> - 🐛 Report issues if you find them
> - 💡 Contributions and improvements welcome!
>
> **Philosophy:** AI doesn't replace understanding, it accelerates development. Use responsibly! 😊

---

## 📚 What is Hardware Validator?

**Hardware Validator** is a collection of comprehensive, automated testing tools for validating Linux system hardware. Born from real-world needs in building reliable LinuxCNC CNC machines, these tools help you:

- ✅ **Verify hardware integrity** before accepting refurbished/used equipment
- ✅ **Detect potential failures** early (SMART, ECC, thermal)
- ✅ **Benchmark performance** to ensure specs match reality
- ✅ **Generate professional reports** for documentation/warranty claims
- ✅ **Make informed decisions** when purchasing hardware

---

## 🛠️ Available Tools

### 1. **Z240 Hardware Validator**
> Comprehensive test suite for HP Z240 SFF Workstation (and similar systems)

**20 Individual Test Scripts:**
- Hardware detection (CPU, Memory, Storage, Network, PCIe)
- ECC memory detection and stress testing
- SMART analysis with wear-level tracking
- Performance benchmarking
- 60-minute system stress test
- Automated report generation

**[📖 Documentation](z240-validator/README.md)** | **[🚀 Quick Start](z240-validator/QUICKSTART.md)**

---

### 2. **Realtime Stress Tool**
> Interactive stress testing for LinuxCNC latency validation

**Features:**
- Realtime optimization checker (PREEMPT_RT, CPU isolation, etc.)
- CPU, Disk, and Network stress generators
- 3 predefined profiles (Standard, EtherCAT Heavy, Minimal)
- Custom stress test configuration
- Integrates with `latencyhistogram`
- Auto-downloads optimize-realtime.sh when needed

**Use Case:** Generate realistic CNC machine load during latency testing for accurate worst-case measurements.

**[📖 Documentation](realtime-stress-tool/README.md)**

---

## 🚀 Quick Start

```bash
# Clone repository
git clone https://github.com/rokoter/hw-validator.git
cd hw-validator/z240-validator

# Install dependencies
sudo dnf install -y smartmontools hdparm stress-ng sysbench \
                     lm_sensors dmidecode pciutils ethtool \
                     rasdaemon edac-utils fio

# Run all tests
chmod +x *.sh
./00-run-all-tests.sh
```

---

## 🤝 Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md)

---

## 📜 License

MIT License - See [LICENSE](LICENSE)

---

**Made with 🔧 and ❤️ for the hardware enthusiast community**

*Remember: Good hardware testing today prevents expensive problems tomorrow!* 🛡️
