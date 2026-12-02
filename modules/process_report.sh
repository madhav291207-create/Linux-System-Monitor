
#!/bin/bash

# PROCESS MONITORING MODULE

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT_DIR="$BASE_DIR/reports"

mkdir -p "$REPORT_DIR"

echo "=========================================="
echo "         PROCESS MONITORING"
echo "=========================================="

echo
echo "TOP 15 CPU CONSUMING PROCESSES"
echo "------------------------------------------"

ps -eo pid,ppid,user,stat,pcpu,pmem,comm \
    --sort=-pcpu | head -n 16

echo
echo "TOP 15 MEMORY CONSUMING PROCESSES"
echo "------------------------------------------"

ps -eo pid,ppid,user,stat,pcpu,pmem,comm \
    --sort=-pmem | head -n 16

echo
echo "PROCESS SUMMARY"
echo "------------------------------------------"

echo "Total processes: $(ps -e --no-headers | wc -l)"
echo "Running processes: $(ps -e -o stat= | grep -c '^R')"
echo "Sleeping processes: $(ps -e -o stat= | grep -c '^S')"
echo "Zombie processes: $(ps -e -o stat= | grep -c '^Z')"

echo
echo "Process monitoring completed."
echo "=========================================="
