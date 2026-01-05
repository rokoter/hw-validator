# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2025-01-05

### Added
- **NEW TOOL: Realtime Stress Tool** - Interactive stress testing for LinuxCNC latency validation
  - Realtime optimization checker (detects PREEMPT_RT, CPU isolation, etc.)
  - CPU stress generator (configurable threads)
  - Disk I/O stress generator (simulates G-code streaming)
  - Network stress generator (simulates EtherCAT traffic)
  - 3 predefined profiles (Standard, EtherCAT Heavy, Minimal)
  - Custom stress test configuration
  - Integration with optimize-realtime.sh (auto-download option)
  - Interactive menu-driven interface
  - Results tracking and reporting

### Purpose
The Realtime Stress Tool generates realistic CNC machine load during LinuxCNC `latencyhistogram` testing to accurately measure worst-case latency performance. Essential for validating hardware before CNC deployment.

---

## [1.0.1] - 2025-01-05

### Fixed
- **CRITICAL: Added all individual test scripts** - v1.0.0 only contained documentation, not executable scripts
- Added 20 individual test scripts (01-cpu-check.sh through 51-export-results.sh)
- All scripts are now ready-to-run without copy-paste from documentation

### What Went Wrong in v1.0.0

**Root Cause:** During initial release preparation, the test scripts were documented in README.md but not extracted as individual executable files. The release package only contained:
- Documentation (README.md with complete script code blocks)
- Master runner (00-run-all-tests.sh)
- But NO individual test scripts (01-*.sh through 51-*.sh)

**Impact:** Users downloading v1.0.0 could not run individual tests without manually copy-pasting code from README.md.

**Resolution:** v1.0.1 now includes all 20 individual test scripts as executable files, making the toolkit immediately usable.

### Added Scripts in v1.0.1

**Hardware Detection:**
- `01-cpu-check.sh` - CPU detection and configuration
- `02-memory-check.sh` - Memory detection with ECC support
- `02b-ecc-stress-test.sh` - Dedicated ECC stress testing (if ECC detected)
- `03-storage-check.sh` - Storage device detection
- `04-network-check.sh` - Network controller detection
- `05-pcie-check.sh` - PCIe topology analysis

**Performance Testing:**
- `10-cpu-performance.sh` - CPU benchmarking with sysbench
- `11-memory-bandwidth.sh` - Memory bandwidth testing
- `12-memory-stress.sh` - Memory stress testing with ECC monitoring

**Storage Health:**
- `20-ssd-health.sh` - SSD SMART analysis and health check
- `21-hdd-health.sh` - HDD SMART analysis and health check
- `22-ssd-performance.sh` - SSD performance benchmarking
- `23-hdd-performance.sh` - HDD performance testing

**Network Testing:**
- `30-network-setup.sh` - Network interface configuration
- `31-network-performance.sh` - Network card testing

**Stress & Reporting:**
- `40-full-stress.sh` - 60-minute full system stress test
- `41-temperature-monitor.sh` - Temperature monitoring
- `50-generate-report.sh` - Professional report generation
- `51-export-results.sh` - Results export and archival

**Master Runner:**
- `00-run-all-tests.sh` - Orchestrates all tests with progress reporting

### Changed
- Updated QUICKSTART.md to reflect availability of individual scripts
- Improved README.md with clearer script listing
- Enhanced 00-run-all-tests.sh with better error handling

### Notes
- All scripts are now executable (`chmod +x` applied)
- Scripts auto-install required dependencies where possible
- Full backward compatibility with documentation approach

---

## [1.0.0] - 2025-01-05

### Added
- Initial release of Hardware Validator toolkit
- HP Z240 SFF Workstation validation suite
- Complete test protocol documentation (380+ lines)
- Master test runner script (00-run-all-tests.sh)
- ECC memory detection and stress testing
- SMART analysis for SSD/HDD
- Professional report generation
- MIT License
- Comprehensive documentation

### Known Issues
- ⚠️ Individual test scripts (01-51) not included as files
- Users must copy-paste from README.md (FIXED in v1.0.1)

---

## Release Philosophy

**v1.0.0** focused on comprehensive documentation with script examples.

**v1.0.1** delivers fully executable toolkit - no copy-paste required!

Future releases will continue to provide both:
- Executable scripts for immediate use
- Documented code blocks for learning and customization

---

*For the latest updates, visit: https://github.com/rokoter/hw-validator*
