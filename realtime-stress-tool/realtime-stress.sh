#!/bin/bash
# Realtime Stress Tool for LinuxCNC
# Interactive stress testing tool for latency validation
# Author: RoKoTer
# License: MIT

set -e

VERSION="1.0.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
PROFILES_DIR="$SCRIPT_DIR/profiles"
RESULTS_DIR="$SCRIPT_DIR/results"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Ensure results directory exists
mkdir -p "$RESULTS_DIR"

# Banner
show_banner() {
    clear
    echo -e "${BLUE}"
    cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║           REALTIME STRESS TOOL v1.0.0                        ║
║           For LinuxCNC Latency Testing                       ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
    echo ""
}

# Main menu
show_menu() {
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Main Menu:${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo ""
    echo "  [1] Check Realtime Optimizations (recommended first!)"
    echo "  [2] Run Stress Test - Standard Profile (5 min)"
    echo "  [3] Run Stress Test - EtherCAT Heavy (10 min)"
    echo "  [4] Run Stress Test - Minimal (2 min)"
    echo "  [5] Custom Stress Test"
    echo "  [6] View Previous Results"
    echo "  [7] About / Help"
    echo "  [0] Exit"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
}

# Check if running as root
check_root() {
    if [ "$EUID" -eq 0 ]; then
        echo -e "${YELLOW}⚠️  Running as root is not recommended${NC}"
        echo -e "${YELLOW}   Some optimizations checks require sudo, but tool will ask${NC}"
        echo ""
        read -p "Continue anyway? [y/N] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# Check dependencies
check_dependencies() {
    local missing=()
    
    # Check for stress-ng
    if ! command -v stress-ng &> /dev/null; then
        missing+=("stress-ng")
    fi
    
    # Check for bc (for calculations)
    if ! command -v bc &> /dev/null; then
        missing+=("bc")
    fi
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${YELLOW}Missing dependencies: ${missing[*]}${NC}"
        echo ""
        read -p "Install now? [Y/n] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            echo "Installing dependencies..."
            if command -v apt-get &> /dev/null; then
                sudo apt-get update && sudo apt-get install -y "${missing[@]}"
            elif command -v dnf &> /dev/null; then
                sudo dnf install -y "${missing[@]}"
            elif command -v yum &> /dev/null; then
                sudo yum install -y "${missing[@]}"
            else
                echo -e "${RED}Could not detect package manager${NC}"
                echo "Please install manually: ${missing[*]}"
                exit 1
            fi
        else
            echo -e "${RED}Cannot continue without dependencies${NC}"
            exit 1
        fi
    fi
}

# Option 1: Check Realtime Optimizations
check_optimizations() {
    clear
    if [ -f "$LIB_DIR/optimization-checker.sh" ]; then
        bash "$LIB_DIR/optimization-checker.sh"
    else
        echo -e "${RED}Error: optimization-checker.sh not found${NC}"
    fi
    echo ""
    read -p "Press Enter to continue..."
}

# Option 2-4: Run stress test with profile
run_stress_profile() {
    local profile=$1
    local profile_file="$PROFILES_DIR/${profile}.conf"
    
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Running Stress Test: ${profile}${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ ! -f "$profile_file" ]; then
        echo -e "${RED}Error: Profile not found: $profile_file${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    # Source profile
    source "$profile_file"
    
    # Show configuration
    echo "Configuration:"
    echo "  Duration: ${DURATION}s"
    echo "  CPU Threads: ${CPU_THREADS}"
    echo "  Disk I/O: ${DISK_IO}"
    echo "  Network Stress: ${NETWORK_STRESS}"
    echo ""
    
    read -p "Start stress test? [Y/n] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Nn]$ ]]; then
        return
    fi
    
    # Run stress test
    run_stress_test "$DURATION" "$CPU_THREADS" "$DISK_IO" "$NETWORK_STRESS" "$profile"
}

# Core stress test function
run_stress_test() {
    local duration=$1
    local cpu_threads=$2
    local disk_io=$3
    local network=$4
    local profile_name=$5
    
    local timestamp=$(date +%Y%m%d-%H%M%S)
    local result_file="$RESULTS_DIR/stress-${profile_name}-${timestamp}.log"
    
    echo "" | tee "$result_file"
    echo "Starting stress test at $(date)" | tee -a "$result_file"
    echo "" | tee -a "$result_file"
    
    # Build stress-ng command
    local stress_cmd="stress-ng"
    
    # CPU stress
    if [ "$cpu_threads" -gt 0 ]; then
        stress_cmd="$stress_cmd --cpu $cpu_threads"
        echo "✓ CPU stress: $cpu_threads threads" | tee -a "$result_file"
    fi
    
    # Disk I/O stress
    if [ "$disk_io" = "yes" ]; then
        stress_cmd="$stress_cmd --hdd 2"
        echo "✓ Disk I/O stress: enabled" | tee -a "$result_file"
    fi
    
    # Add timeout
    stress_cmd="$stress_cmd --timeout ${duration}s --metrics-brief"
    
    echo "" | tee -a "$result_file"
    
    # Start network stress in background if enabled
    local network_pid=""
    if [ "$network" = "yes" ]; then
        echo "✓ Network stress: enabled (ping flood)" | tee -a "$result_file"
        bash "$LIB_DIR/network-stress.sh" "$duration" >> "$result_file" 2>&1 &
        network_pid=$!
    fi
    
    # Start disk stress in background if enabled
    local disk_pid=""
    if [ "$disk_io" = "yes" ]; then
        bash "$LIB_DIR/disk-stress.sh" "$duration" >> "$result_file" 2>&1 &
        disk_pid=$!
    fi
    
    echo "" | tee -a "$result_file"
    echo "Running stress test for ${duration} seconds..." | tee -a "$result_file"
    echo "Watch system performance in another terminal:" | tee -a "$result_file"
    echo "  htop  (CPU/Memory)" | tee -a "$result_file"
    echo "  iotop (Disk I/O)" | tee -a "$result_file"
    echo "" | tee -a "$result_file"
    
    # Show countdown
    local remaining=$duration
    while [ $remaining -gt 0 ]; do
        echo -ne "\rTime remaining: ${remaining}s  " | tee -a "$result_file"
        sleep 1
        remaining=$((remaining - 1))
    done
    
    echo "" | tee -a "$result_file"
    echo "" | tee -a "$result_file"
    
    # Run CPU stress (blocking)
    if [ "$cpu_threads" -gt 0 ]; then
        $stress_cmd 2>&1 | tee -a "$result_file"
    else
        # If no CPU stress, just wait
        sleep "$duration"
    fi
    
    # Wait for background processes
    if [ -n "$network_pid" ]; then
        wait "$network_pid" 2>/dev/null || true
    fi
    if [ -n "$disk_pid" ]; then
        wait "$disk_pid" 2>/dev/null || true
    fi
    
    echo "" | tee -a "$result_file"
    echo "Stress test completed at $(date)" | tee -a "$result_file"
    echo "" | tee -a "$result_file"
    echo "Results saved to: $result_file" | tee -a "$result_file"
    echo ""
    
    read -p "Press Enter to continue..."
}

# Option 5: Custom stress test
custom_stress_test() {
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Custom Stress Test Configuration${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    # Duration
    read -p "Duration in seconds [default: 300]: " duration
    duration=${duration:-300}
    
    # CPU threads
    local max_cpu=$(nproc)
    read -p "CPU threads [0-${max_cpu}, default: ${max_cpu}]: " cpu_threads
    cpu_threads=${cpu_threads:-$max_cpu}
    
    # Disk I/O
    read -p "Enable disk I/O stress? [Y/n]: " disk_choice
    disk_choice=${disk_choice:-Y}
    if [[ $disk_choice =~ ^[Yy]$ ]]; then
        disk_io="yes"
    else
        disk_io="no"
    fi
    
    # Network
    read -p "Enable network stress? [Y/n]: " network_choice
    network_choice=${network_choice:-Y}
    if [[ $network_choice =~ ^[Yy]$ ]]; then
        network="yes"
    else
        network="no"
    fi
    
    echo ""
    echo "Configuration summary:"
    echo "  Duration: ${duration}s"
    echo "  CPU Threads: ${cpu_threads}"
    echo "  Disk I/O: ${disk_io}"
    echo "  Network: ${network}"
    echo ""
    
    read -p "Start test? [Y/n] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        run_stress_test "$duration" "$cpu_threads" "$disk_io" "$network" "custom"
    fi
}

# Option 6: View previous results
view_results() {
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Previous Test Results${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ ! -d "$RESULTS_DIR" ] || [ -z "$(ls -A "$RESULTS_DIR" 2>/dev/null)" ]; then
        echo "No previous results found."
        echo ""
        read -p "Press Enter to continue..."
        return
    fi
    
    local files=($(ls -t "$RESULTS_DIR"/*.log 2>/dev/null))
    
    if [ ${#files[@]} -eq 0 ]; then
        echo "No previous results found."
        echo ""
        read -p "Press Enter to continue..."
        return
    fi
    
    echo "Found ${#files[@]} previous test(s):"
    echo ""
    
    local i=1
    for file in "${files[@]}"; do
        local basename=$(basename "$file")
        local size=$(du -h "$file" | cut -f1)
        echo "  [$i] $basename ($size)"
        i=$((i + 1))
    done
    
    echo ""
    read -p "Enter number to view (0 to cancel): " choice
    
    if [ "$choice" -eq 0 ] 2>/dev/null; then
        return
    fi
    
    if [ "$choice" -ge 1 ] && [ "$choice" -le ${#files[@]} ]; then
        local selected="${files[$((choice - 1))]}"
        clear
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}Result: $(basename "$selected")${NC}"
        echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
        echo ""
        cat "$selected"
        echo ""
    else
        echo "Invalid choice"
    fi
    
    read -p "Press Enter to continue..."
}

# Option 7: About / Help
show_about() {
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}About Realtime Stress Tool${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    echo "Version: $VERSION"
    echo "Author: RoKoTer"
    echo "License: MIT"
    echo ""
    echo "Purpose:"
    echo "  Generate realistic system load during LinuxCNC latency testing"
    echo "  to accurately measure worst-case latency performance."
    echo ""
    echo "Usage:"
    echo "  1. First, check realtime optimizations (Option 1)"
    echo "  2. Start LinuxCNC latency test in another terminal:"
    echo "     latencyhistogram"
    echo "  3. Run stress test (Options 2-5)"
    echo "  4. Observe latency results in latencyhistogram"
    echo ""
    echo "Profiles:"
    echo "  Standard - Typical CNC machine load (5 min)"
    echo "  EtherCAT Heavy - High EtherCAT traffic simulation (10 min)"
    echo "  Minimal - Light baseline test (2 min)"
    echo ""
    echo "Dependencies:"
    echo "  - stress-ng (CPU/memory stress)"
    echo "  - bc (calculations)"
    echo "  - ping (network stress)"
    echo "  - dd (disk stress)"
    echo ""
    echo "Repository:"
    echo "  https://github.com/rokoter/hw-validator"
    echo ""
    read -p "Press Enter to continue..."
}

# Main loop
main() {
    check_root
    check_dependencies
    
    while true; do
        show_banner
        show_menu
        
        read -p "Enter choice [0-7]: " choice
        
        case $choice in
            1)
                check_optimizations
                ;;
            2)
                run_stress_profile "linuxcnc-standard"
                ;;
            3)
                run_stress_profile "ethercat-heavy"
                ;;
            4)
                run_stress_profile "minimal"
                ;;
            5)
                custom_stress_test
                ;;
            6)
                view_results
                ;;
            7)
                show_about
                ;;
            0)
                echo ""
                echo "Exiting. Good luck with your latency testing!"
                echo ""
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid choice. Please try again.${NC}"
                sleep 2
                ;;
        esac
    done
}

# Run main
main
