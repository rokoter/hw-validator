#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
cat << "BANNER"
╔══════════════════════════════════════════════════════════════╗
║           HP Z240 HARDWARE VALIDATOR v1.0.1                  ║
║          Comprehensive System Testing Suite                  ║
╚══════════════════════════════════════════════════════════════╝
BANNER
echo -e "${NC}"

echo ""
echo "Estimated time: 2.5 hours (includes 60-min stress test)"
echo ""
read -p "Press Enter to start, or Ctrl+C to abort..."

RESULTS_DIR="$HOME/z240-test-results-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$RESULTS_DIR"
LOG_FILE="$RESULTS_DIR/test-execution.log"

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
            echo -e "${RED}✗ $description failed${NC}" | tee -a "$LOG_FILE"
            echo -e "${YELLOW}Continuing...${NC}"
        fi
    else
        echo -e "${RED}✗ Script not found: $script${NC}"
    fi
    sleep 2
}

START_TIME=$(date +%s)

echo -e "${BLUE}PHASE 1: HARDWARE DETECTION${NC}"
run_test "01-cpu-check.sh" "CPU Detection"
run_test "02-memory-check.sh" "Memory Detection"
if grep -q "ECC" "$LOG_FILE" 2>/dev/null; then
    run_test "02b-ecc-stress-test.sh" "ECC Memory Stress"
fi
run_test "03-storage-check.sh" "Storage Detection"
run_test "04-network-check.sh" "Network Detection"
run_test "05-pcie-check.sh" "PCIe Topology"

echo -e "${BLUE}PHASE 2: PERFORMANCE TESTS${NC}"
run_test "10-cpu-performance.sh" "CPU Performance"
run_test "11-memory-bandwidth.sh" "Memory Bandwidth"
run_test "12-memory-stress.sh" "Memory Stress"

echo -e "${BLUE}PHASE 3: STORAGE HEALTH${NC}"
run_test "20-ssd-health.sh" "SSD SMART Health"
run_test "21-hdd-health.sh" "HDD SMART Health"
run_test "22-ssd-performance.sh" "SSD Performance"
run_test "23-hdd-performance.sh" "HDD Performance"

echo -e "${BLUE}PHASE 4: NETWORK${NC}"
run_test "30-network-setup.sh" "Network Setup"
run_test "31-network-performance.sh" "Network Performance"

echo -e "${BLUE}PHASE 5: STRESS TEST (60 min)${NC}"
run_test "40-full-stress.sh" "System Stress Test"
run_test "41-temperature-monitor.sh" "Temperature Analysis"

echo -e "${BLUE}PHASE 6: REPORT GENERATION${NC}"
run_test "50-generate-report.sh" "Generate Report"
run_test "51-export-results.sh" "Export Results"

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))

echo ""
echo -e "${GREEN}TESTING COMPLETE!${NC}"
echo "Duration: ${HOURS}h ${MINUTES}m"
echo "Results: $RESULTS_DIR/"
