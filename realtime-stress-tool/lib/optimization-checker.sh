#!/bin/bash
# Realtime Optimization Checker
# Checks system for realtime performance optimizations
# Author: RoKoTer
# License: MIT

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           REALTIME OPTIMIZATION CHECK                        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Counters
CHECKS_PASSED=0
CHECKS_FAILED=0
CHECKS_WARNING=0
RECOMMENDATIONS=()

check_pass() {
    echo -e "  ${GREEN}✅ $1${NC}"
    CHECKS_PASSED=$((CHECKS_PASSED + 1))
}

check_fail() {
    echo -e "  ${RED}❌ $1${NC}"
    CHECKS_FAILED=$((CHECKS_FAILED + 1))
}

check_warn() {
    echo -e "  ${YELLOW}⚠️  $1${NC}"
    CHECKS_WARNING=$((CHECKS_WARNING + 1))
}

add_recommendation() {
    RECOMMENDATIONS+=("$1")
}

# ============================================================================
# KERNEL CHECKS
# ============================================================================

echo -e "${BLUE}═══ Kernel Configuration ═══${NC}"
echo ""

# Check kernel version
KERNEL_VERSION=$(uname -r)
echo "Kernel Version: $KERNEL_VERSION"

# Check for PREEMPT_RT
if uname -v | grep -q "PREEMPT_RT\|PREEMPT RT"; then
    check_pass "Realtime kernel (PREEMPT_RT) detected"
elif uname -v | grep -q "PREEMPT"; then
    check_warn "Preemptible kernel detected (not full RT)"
    add_recommendation "Install PREEMPT_RT kernel for best realtime performance"
else
    check_fail "No preemption detected - standard kernel"
    add_recommendation "Install PREEMPT_RT kernel: https://wiki.linuxcnc.org/cgi-bin/wiki.pl?Latency-Test"
fi

# Check kernel command line parameters
CMDLINE=$(cat /proc/cmdline)

# Check for isolcpus
if echo "$CMDLINE" | grep -q "isolcpus="; then
    ISOLATED_CPUS=$(echo "$CMDLINE" | grep -o 'isolcpus=[^ ]*' | cut -d= -f2)
    check_pass "CPU isolation configured: $ISOLATED_CPUS"
else
    check_warn "CPU isolation not configured"
    add_recommendation "Configure CPU isolation in GRUB: isolcpus=2,3 (reserve CPUs for LinuxCNC)"
fi

# Check for nohz_full
if echo "$CMDLINE" | grep -q "nohz_full="; then
    check_pass "Tickless mode configured"
else
    check_warn "Tickless mode not configured"
    add_recommendation "Add to GRUB: nohz_full=2,3 (reduce timer interrupts)"
fi

echo ""

# ============================================================================
# CPU CONFIGURATION
# ============================================================================

echo -e "${BLUE}═══ CPU Configuration ═══${NC}"
echo ""

# Check Hyper-Threading
THREADS_PER_CORE=$(lscpu | grep "Thread(s) per core" | awk '{print $4}')
if [ "$THREADS_PER_CORE" = "2" ]; then
    check_fail "Hyper-Threading: ENABLED"
    add_recommendation "Disable Hyper-Threading in BIOS for consistent latency"
elif [ "$THREADS_PER_CORE" = "1" ]; then
    check_pass "Hyper-Threading: DISABLED (optimal)"
else
    check_warn "Hyper-Threading status: unknown"
fi

# Check CPU governor
CPU0_GOV=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)
if [ "$CPU0_GOV" = "performance" ]; then
    check_pass "CPU Governor: performance"
else
    check_warn "CPU Governor: $CPU0_GOV (not optimal)"
    add_recommendation "Set CPU governor to performance: cpupower frequency-set -g performance"
fi

# Check CPU frequency scaling
if [ -f /sys/devices/system/cpu/intel_pstate/no_turbo ]; then
    NO_TURBO=$(cat /sys/devices/system/cpu/intel_pstate/no_turbo)
    if [ "$NO_TURBO" = "1" ]; then
        check_pass "Intel Turbo Boost: DISABLED (optimal)"
    else
        check_warn "Intel Turbo Boost: ENABLED"
        add_recommendation "Disable Turbo Boost: echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo"
    fi
fi

# Check for IRQ balance
if systemctl is-active --quiet irqbalance; then
    check_warn "IRQ Balance service: RUNNING"
    add_recommendation "Disable irqbalance: sudo systemctl disable --now irqbalance"
else
    check_pass "IRQ Balance service: STOPPED (optimal)"
fi

echo ""

# ============================================================================
# MEMORY CONFIGURATION
# ============================================================================

echo -e "${BLUE}═══ Memory Configuration ═══${NC}"
echo ""

# Check swappiness
SWAPPINESS=$(cat /proc/sys/vm/swappiness)
if [ "$SWAPPINESS" -le 10 ]; then
    check_pass "Swappiness: $SWAPPINESS (optimal)"
else
    check_warn "Swappiness: $SWAPPINESS (should be ≤10)"
    add_recommendation "Set swappiness: echo 'vm.swappiness=1' | sudo tee -a /etc/sysctl.conf"
fi

# Check Transparent Huge Pages
if [ -f /sys/kernel/mm/transparent_hugepage/enabled ]; then
    THP=$(cat /sys/kernel/mm/transparent_hugepage/enabled)
    if echo "$THP" | grep -q "\[never\]"; then
        check_pass "Transparent Huge Pages: disabled"
    else
        check_warn "Transparent Huge Pages: enabled"
        add_recommendation "Disable THP: echo never | sudo tee /sys/kernel/mm/transparent_hugepage/enabled"
    fi
fi

# Check available memory
TOTAL_MEM=$(free -g | awk '/^Mem:/{print $2}')
if [ "$TOTAL_MEM" -ge 4 ]; then
    check_pass "Total RAM: ${TOTAL_MEM}GB (sufficient)"
else
    check_warn "Total RAM: ${TOTAL_MEM}GB (4GB+ recommended)"
fi

echo ""

# ============================================================================
# USER/GROUP CONFIGURATION
# ============================================================================

echo -e "${BLUE}═══ User & Group Configuration ═══${NC}"
echo ""

# Check if user is in realtime group
if groups | grep -q "realtime"; then
    check_pass "User in 'realtime' group"
else
    check_warn "User NOT in 'realtime' group"
    add_recommendation "Add user to realtime group: sudo usermod -a -G realtime $USER"
fi

# Check realtime limits
if [ -f /etc/security/limits.d/realtime.conf ] || grep -q "rtprio" /etc/security/limits.conf 2>/dev/null; then
    check_pass "Realtime limits configured"
else
    check_warn "Realtime limits not configured"
    add_recommendation "Configure RT limits in /etc/security/limits.d/realtime.conf"
fi

echo ""

# ============================================================================
# SUMMARY
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}Summary:${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}Passed:${NC}  $CHECKS_PASSED"
echo -e "  ${YELLOW}Warnings:${NC} $CHECKS_WARNING"
echo -e "  ${RED}Failed:${NC}  $CHECKS_FAILED"
echo ""

# Overall verdict
TOTAL_CHECKS=$((CHECKS_PASSED + CHECKS_WARNING + CHECKS_FAILED))
PASS_PERCENTAGE=$((CHECKS_PASSED * 100 / TOTAL_CHECKS))

if [ "$CHECKS_FAILED" -eq 0 ] && [ "$CHECKS_WARNING" -eq 0 ]; then
    echo -e "${GREEN}✅ Excellent! System is optimally configured for realtime${NC}"
elif [ "$CHECKS_FAILED" -eq 0 ]; then
    echo -e "${YELLOW}⚠️  Good, but some optimizations recommended${NC}"
elif [ "$PASS_PERCENTAGE" -ge 50 ]; then
    echo -e "${YELLOW}⚠️  Acceptable, but improvements needed${NC}"
else
    echo -e "${RED}❌ Poor realtime configuration - multiple issues found${NC}"
fi

echo ""

# ============================================================================
# RECOMMENDATIONS
# ============================================================================

if [ ${#RECOMMENDATIONS[@]} -gt 0 ]; then
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}Recommendations:${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    for i in "${!RECOMMENDATIONS[@]}"; do
        echo "  $((i + 1)). ${RECOMMENDATIONS[$i]}"
    done
    
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    
    # Offer to download optimize-realtime.sh
    echo "For automated optimization, you can use optimize-realtime.sh"
    echo "from: https://github.com/rokoter/LinuxCNC/blob/feature-installer/installer/modules/optimize-realtime.sh"
    echo ""
    
    read -p "Download and run optimize-realtime.sh now? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        echo "Downloading optimize-realtime.sh..."
        
        OPTIMIZE_SCRIPT=$(mktemp)
        if wget -q -O "$OPTIMIZE_SCRIPT" "https://raw.githubusercontent.com/rokoter/LinuxCNC/feature-installer/installer/modules/optimize-realtime.sh"; then
            chmod +x "$OPTIMIZE_SCRIPT"
            echo "Downloaded successfully!"
            echo ""
            echo "Running optimize-realtime.sh..."
            echo ""
            bash "$OPTIMIZE_SCRIPT"
            rm -f "$OPTIMIZE_SCRIPT"
        else
            echo -e "${RED}Failed to download optimize-realtime.sh${NC}"
            echo "Please download manually from GitHub"
            rm -f "$OPTIMIZE_SCRIPT"
        fi
    fi
else
    echo -e "${GREEN}No recommendations - system is well optimized!${NC}"
fi

echo ""
