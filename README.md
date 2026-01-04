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

## 🎯 Use Cases

### For System Builders:
- Pre-acceptance testing of refurbished workstations
- Component validation before integration
- Baseline performance documentation
- Warranty verification testing

### For CNC/Industrial:
- LinuxCNC controller hardware validation
- Real-time system capability testing
- EtherCAT/realtime network validation
- Industrial PC acceptance testing

### For IT Professionals:
- Datacenter hardware intake testing
- Server component validation
- Storage reliability verification
- Network card performance testing

### For Enthusiasts:
- Used hardware verification (eBay, marketplace)
- System stability validation
- Overclocking stability testing
- PC build quality assurance

---

## 🛠️ Available Tools

### 1. **Z240 Hardware Validator** 
> Comprehensive test suite for HP Z240 SFF Workstation (and similar Intel Xeon/Core systems)

**Features:**
- Complete BIOS-level hardware inventory
- CPU performance and thermal testing
- **ECC memory detection and stress testing**
- SSD/HDD SMART analysis with wear-level tracking
- Network card validation (Intel i350, etc.)
- PCIe topology verification
- 60-minute system stability test
- Automated report generation

**Target Systems:**
- HP Z240, Z230, Z220 SFF/Tower
- Dell Precision T3620, T3600 series
- Similar Intel Xeon E3/E5 workstations
- Generic Intel Core i5/i7 systems (partial support)

**[📖 Documentation](z240-validator/README.md)** | **[🚀 Quick Start](z240-validator/QUICKSTART.md)**

---

## 🚀 Quick Start

### Prerequisites

**Operating System:**
- Fedora 38+ Live USB (recommended)
- Ubuntu 22.04+ Live USB
- Any modern Linux Live environment

**Required Packages:**
```bash
sudo dnf install -y smartmontools hdparm stress-ng sysbench \
                     lm_sensors dmidecode pciutils usbutils \
                     ethtool rasdaemon edac-utils fio
```

**Hardware Access:**
- USB bootable system
- Target hardware for testing
- (Optional) Network for remote monitoring

### Installation

**Option 1: Clone the repository**
```bash
git clone https://github.com/rokoter/hw-validator.git
cd hw-validator
```

**Option 2: Download release**
```bash
wget https://github.com/rokoter/hw-validator/releases/latest/download/hw-validator.zip
unzip hw-validator.zip
cd hw-validator
```

### Run Your First Test

**For HP Z240 (or similar workstation):**
```bash
cd z240-validator
chmod +x *.sh
./00-run-all-tests.sh
```

**For custom testing:**
```bash
# Run individual test scripts
./01-cpu-check.sh
./02-memory-check.sh
./20-ssd-health.sh
# etc...
```

**Generate report:**
```bash
./50-generate-report.sh
```

---

## 📊 Example Output

```
╔══════════════════════════════════════════════════════════════╗
║          HP Z240 SFF HARDWARE TEST REPORT                    ║
╚══════════════════════════════════════════════════════════════╝

Test Date: 2025-01-05 14:32:01
System: HP Z240 SFF Workstation
CPU: Intel Xeon E3-1240 v5 @ 3.50GHz
Memory: 8GB DDR4 ECC (✅ ECC Active, 0 errors)
Storage: 256GB SSD (✅ SMART: PASSED, 95% life remaining)
         500GB HDD (✅ SMART: PASSED, 0 reallocated sectors)
Network: Intel i350-T2 Dual Port (✅ Both ports functional)

───────────────────────────────────────────────────────────────
VERDICT: ✅ ACCEPT - Hardware meets specifications
───────────────────────────────────────────────────────────────
```

---

## 🗺️ Roadmap

### v1.1 (Planned - Q1 2025)
- [ ] Dell Precision validator
- [ ] Automated BIOS optimization recommendations
- [ ] Latency testing for real-time systems
- [ ] Web-based report viewer

### v1.2 (Planned - Q2 2025)
- [ ] Network performance testing suite
- [ ] GPU validation tools
- [ ] Storage benchmark database
- [ ] Comparison tool (your system vs reference)

### v2.0 (Future)
- [ ] GUI application
- [ ] Live monitoring dashboard
- [ ] Remote testing capability
- [ ] Historical trend analysis

---

## 🤝 Contributing

Contributions are welcome! Whether you:

- 🐛 Found a bug? Open an issue
- 💡 Have a feature idea? Start a discussion
- 🔧 Fixed something? Submit a PR
- 📖 Improved docs? PRs welcome
- 🧪 Tested on new hardware? Share results!

**Contribution Guidelines:**
1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Test your changes thoroughly
4. Commit with clear messages
5. Push to branch
6. Open Pull Request

**Code Style:**
- Bash: Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- Comments: Explain *why*, not *what*
- Error handling: Always check exit codes
- User feedback: Clear, actionable messages

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

**TL;DR:** You can use this freely, commercially or personally, with attribution. No warranty provided (test at your own risk!).

---

## 🙏 Acknowledgments

**Created by:** RoKoTer  
**AI Assistant:** Claude (Anthropic)  
**Inspiration:** Real-world need for reliable LinuxCNC controller hardware  
**Special Thanks:** 
- HP for building robust workstations
- The Linux hardware testing community
- Everyone who's ever bought "refurbished" and got burned 😅

---

## 📞 Support & Community

- **Issues:** [GitHub Issues](https://github.com/rokoter/hw-validator/issues)
- **Discussions:** [GitHub Discussions](https://github.com/rokoter/hw-validator/discussions)
- **Email:** hardware-validator@rokoter.nl
- **Website:** [Coming Soon]

---

## ⚡ Pro Tips

**Before Buying Refurbished Hardware:**
```bash
# Boot vendor's system with your Live USB
# Run hw-validator tests
# If any critical failures → walk away
# If all pass → negotiate better price with test proof 😉
```

**For Maximum Confidence:**
```bash
# Run extended tests
./40-full-stress.sh  # 60 minutes
# Leave overnight if possible
./60-overnight-stress.sh  # 8+ hours (future feature)
```

**Document Everything:**
```bash
# Always generate report
./50-generate-report.sh
# Save to cloud before accepting hardware
./51-export-results.sh
```

---

## 🎯 Project Goals

1. **Accessibility:** Anyone should be able to validate hardware
2. **Reliability:** Catch issues before they cost money/time
3. **Education:** Learn what healthy hardware looks like
4. **Transparency:** Open-source, auditable, trustworthy
5. **Community:** Share knowledge, improve together

---

## 📈 Stats

![GitHub stars](https://img.shields.io/github/stars/rokoter/hw-validator?style=social)
![GitHub forks](https://img.shields.io/github/forks/rokoter/hw-validator?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/rokoter/hw-validator?style=social)

---

<div align="center">

**Made with 🔧 and ❤️ for the hardware enthusiast community**

[⭐ Star this repo](https://github.com/rokoter/hw-validator) • [🐛 Report Bug](https://github.com/rokoter/hw-validator/issues) • [💡 Request Feature](https://github.com/rokoter/hw-validator/issues)

</div>

---

## 🔖 Version History

**v1.0.0** (2025-01-05) - Initial Release
- ✅ HP Z240 validator with full test suite
- ✅ ECC memory testing
- ✅ SMART analysis
- ✅ Network validation
- ✅ Automated reporting

---

*Remember: Good hardware testing today prevents expensive problems tomorrow!* 🛡️
