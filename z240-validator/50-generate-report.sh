#!/bin/bash
echo "=== GENERATING HARDWARE TEST REPORT ==="

REPORT="~/HP-Z240-Test-Report-$(date +%Y%m%d).txt"

cat > $REPORT << 'ENDREPORT'
╔══════════════════════════════════════════════════════════════╗
║          HP Z240 SFF HARDWARE TEST REPORT                    ║
╚══════════════════════════════════════════════════════════════╝

ENDREPORT

echo "Test Date: $(date)" >> $REPORT
echo "" >> $REPORT

echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 1: SYSTEM INFORMATION" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
uname -a >> $REPORT
echo "" >> $REPORT
sudo dmidecode -t system >> $REPORT

echo "" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 2: CPU" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
lscpu >> $REPORT

echo "" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 3: MEMORY" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
free -h >> $REPORT

echo "" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 4: STORAGE" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
lsblk -o NAME,SIZE,TYPE,MODEL >> $REPORT
echo "" >> $REPORT
echo "=== SSD SMART ===" >> $REPORT
sudo smartctl -H /dev/sda >> $REPORT 2>&1
echo "" >> $REPORT
echo "=== HDD SMART ===" >> $REPORT
sudo smartctl -H /dev/sdb >> $REPORT 2>&1

echo "" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 5: NETWORK" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
lspci | grep -i ethernet >> $REPORT
echo "" >> $REPORT
ip link show >> $REPORT

echo "" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "SECTION 6: TEST RESULTS SUMMARY" >> $REPORT
echo "───────────────────────────────────────────────────────────────" >> $REPORT
echo "" >> $REPORT
cat >> $REPORT << 'SUMMARY'

☐ BIOS: Version ________ Date ________
☐ CPU: All cores detected [ PASS / FAIL ]
☐ Memory: 8GB detected [ PASS / FAIL ]
☐ Memory Test: No errors [ PASS / FAIL ]
☐ SSD: 256GB detected [ PASS / FAIL ]
☐ SSD SMART: Healthy [ PASS / FAIL ]
☐ HDD: 500GB detected [ PASS / FAIL ]
☐ HDD SMART: Healthy [ PASS / FAIL ]
☐ Network: i350-T2 detected [ PASS / FAIL ]
☐ Stress Test: 60 min stable [ PASS / FAIL ]

───────────────────────────────────────────────────────────────
OVERALL VERDICT: [ ACCEPT / REJECT / NEEDS ATTENTION ]
───────────────────────────────────────────────────────────────
SUMMARY

echo "Report generated: $REPORT"
echo ""
echo "Review and fill in test results manually"
cat $REPORT
