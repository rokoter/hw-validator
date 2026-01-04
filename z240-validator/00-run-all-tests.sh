#!/bin/bash
# HP Z240 Hardware Validator - Master Test Script
# Version: 1.0.0
# Author: RoKoTer (with Claude AI assistance)
# License: MIT

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║           HP Z240 HARDWARE VALIDATOR v1.0                    ║
║                                                              ║
║          Comprehensive System Testing Suite                  ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo ""
echo "This will run a complete hardware validation test suite."
echo "Estimated time: 2.5 hours (includes 60-min stress test)"
echo ""
echo -e "${YELLOW}Make sure you have:${NC}"
echo "  ✓ Booted from Fedora Live USB"
echo "  ✓ Installed required packages (see QUICKSTART.md)"
echo "  ✓ At least 3 hours of time"
echo "  ✓ Stable power connection"
echo ""

read -p "Press Enter to start testing, or Ctrl+C to abort..."

# Create results directory
RESULTS_DIR="$HOME/z240-test-results-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$RESULTS_DIR"

echo ""
echo -e "${GREEN}Results will be saved to: $RESULTS_DIR${NC}"
echo ""

# Log file
LOG_FILE="$RESULTS_DIR/test-execution.log"

# Helper function for running tests
run_test() {
    local script=$1
    local description=$2
    
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Running: $description${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ -f "$script" ]; then
        chmod +x "$script"
        if ./"$script" 2>&1 | tee -a "$LOG_FILE"; then
            echo -e "${GREEN}✓ $description completed${NC}" | tee -a "$LOG_FILE"
        else
            echo -e "${RED}✗ $description failed (exit code: $?)${NC}" | tee -a "$LOG_FILE"
            echo -e "${YELLOW}Continuing with next test...${NC}"
        fi
    else
        echo -e "${RED}✗ Script not found: $script${NC}" | tee -a "$LOG_FILE"
    fi
    
    sleep 2
}

# Start timestamp
START_TIME=$(date +%s)

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}       PHASE 1: HARDWARE DETECTION (5 min)         ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

run_test "01-cpu-check.sh" "CPU Detection"
run_test "02-memory-check.sh" "Memory Detection & ECC Check"

# Check if ECC was detected
if grep -q "ECC" "$LOG_FILE" 2>/dev/null; then
    echo -e "${GREEN}ECC RAM detected! Running dedicated ECC test...${NC}"
    run_test "02b-ecc-stress-test.sh" "ECC Memory Stress Test"
fi

run_test "03-storage-check.sh" "Storage Detection"
run_test "04-network-check.sh" "Network Detection"
run_test "05-pcie-check.sh" "PCIe Topology"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}      PHASE 2: PERFORMANCE TESTS (20 min)          ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

run_test "10-cpu-performance.sh" "CPU Performance"
run_test "11-memory-bandwidth.sh" "Memory Bandwidth"
run_test "12-memory-stress.sh" "Memory Stress Test"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   PHASE 3: STORAGE HEALTH & PERFORMANCE (30 min) ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

run_test "20-ssd-health.sh" "SSD SMART Health Check"
run_test "21-hdd-health.sh" "HDD SMART Health Check"
run_test "22-ssd-performance.sh" "SSD Performance Benchmark"
run_test "23-hdd-performance.sh" "HDD Performance Benchmark"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}       PHASE 4: NETWORK VALIDATION (15 min)        ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

run_test "30-network-setup.sh" "Network Interface Setup"
run_test "31-network-performance.sh" "Network Performance"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   PHASE 5: STRESS & STABILITY TEST (60 min)       ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Starting 60-minute stress test...${NC}"
echo -e "${YELLOW}This will max out CPU, memory, and disk.${NC}"
echo -e "${YELLOW}Watch for system freezes or thermal throttling.${NC}"
echo ""

run_test "40-full-stress.sh" "Full System Stress Test"
run_test "41-temperature-monitor.sh" "Temperature Analysis"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${BLUE}         PHASE 6: REPORT GENERATION (5 min)        ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

run_test "50-generate-report.sh" "Generate Summary Report"
run_test "51-export-results.sh" "Export All Results"

# End timestamp
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}         TESTING COMPLETE!                         ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo ""
echo "Total test duration: ${HOURS}h ${MINUTES}m"
echo ""
echo "Results saved to:"
echo "  $RESULTS_DIR/"
echo ""
echo "Next steps:"
echo "  1. Review test report: cat $RESULTS_DIR/*Report*.txt"
echo "  2. Check for critical failures"
echo "  3. Make accept/reject decision"
echo ""
echo -e "${YELLOW}Decision criteria:${NC}"
echo -e "${RED}  ✗ REJECT if: SSD/HDD SMART failed, ECC uncorrectable errors, crashes${NC}"
echo -e "${GREEN}  ✓ ACCEPT if: All tests passed, temps <80°C, 0 critical errors${NC}"
echo -e "${YELLOW}  ⚠ INVESTIGATE if: Minor issues (old drives, high temps)${NC}"
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo ""

# Final verdict prompt
echo "Based on the test results, what is your decision?"
echo ""
echo "  1) ACCEPT - Hardware meets requirements"
echo "  2) REJECT - Critical failures detected"
echo "  3) INVESTIGATE - Need more information"
echo "  4) SKIP - Will decide later"
echo ""
read -p "Enter choice (1-4): " DECISION

case $DECISION in
    1)
        echo -e "${GREEN}✓ Hardware ACCEPTED${NC}" | tee -a "$LOG_FILE"
        echo "Recommendation: Save this report as baseline documentation"
        ;;
    2)
        echo -e "${RED}✗ Hardware REJECTED${NC}" | tee -a "$LOG_FILE"
        echo "Recommendation: Return to seller or request replacement parts"
        ;;
    3)
        echo -e "${YELLOW}⚠ Needs INVESTIGATION${NC}" | tee -a "$LOG_FILE"
        echo "Recommendation: Review detailed logs, consult expert if needed"
        ;;
    4)
        echo "Decision deferred - review report later"
        ;;
    *)
        echo "Invalid choice - please review report manually"
        ;;
esac

echo ""
echo "Thank you for using HP Z240 Hardware Validator!"
echo "Report bugs or share feedback: https://github.com/rokoter/hw-validator"
echo ""
