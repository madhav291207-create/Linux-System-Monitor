#!/usr/bin/env bash

# ==========================================
# LINUX SYSTEM MONITOR - MASTER DEMONSTRATION
# ==========================================

PROJECT_DIR="$HOME/Linux_System_Monitor"
cd "$PROJECT_DIR" || exit 1

clear

line() {
    echo
    echo "=================================================="
    echo "$1"
    echo "=================================================="
}

pause() {
    echo
    read -r -p "Press ENTER to continue..."
}

line "LINUX SYSTEM MONITOR PROJECT"
echo "Project: Linux System Monitor"
echo "Platform: Kali Linux"
echo "Resource Control: Linux cgroups v2"
echo "Service Manager: systemd"
echo "Demonstration Date: $(date)"

pause

# ==========================================
# 1. PROJECT STRUCTURE
# ==========================================

line "1. PROJECT DIRECTORY AND MODULES"

find . -maxdepth 2 -type f | sort

pause

# ==========================================
# 2. SYSTEM RESOURCE MONITORING
# ==========================================

line "2. SYSTEM RESOURCE MONITORING"

echo "--- CPU INFORMATION ---"
lscpu | grep -E 'Model name|CPU\(s\)|Architecture' | head -5

echo
echo "--- CPU USAGE ---"
top -bn1 | head -5

echo
echo "--- MEMORY USAGE ---"
free -h

echo
echo "--- DISK USAGE ---"
df -h /

pause

# ==========================================
# 3. AUTOMATIC CPU THRESHOLD MONITORING
# ==========================================

line "3. AUTOMATIC CPU THRESHOLD MONITORING"

echo "Configured CPU thresholds:"
cat config/thresholds.conf

echo
echo "Monitoring service:"
systemctl is-active linux-system-monitor.service

echo
echo "Recent monitoring alerts:"
tail -n 12 logs/monitor.log

pause

# ==========================================
# 4. CPU RESOURCE CONTROL
# ==========================================

line "4. CPU RESOURCE CONTROL USING CGROUPS V2"

if [[ -f modules/resource_control.sh ]]; then
    source modules/resource_control.sh

    echo "Creating a temporary CPU-intensive test process..."

    yes > /dev/null &
    TEST_PID=$!

    trap 'kill "$TEST_PID" 2>/dev/null || true' EXIT

    sleep 2

    echo
    echo "TEST PROCESS:"
    ps -p "$TEST_PID" -o pid,stat,comm,%cpu

    echo
    echo "Applying 20% CPU limit..."

    if limit_process "$TEST_PID" 20; then
        echo
        echo "CPU LIMIT APPLIED SUCCESSFULLY"
    else
        echo "CPU limit operation failed. Check the module output."
    fi

    pause

    # ==========================================
    # 5. CGROUP VERIFICATION
    # ==========================================

    line "5. CPU THROTTLING AND CGROUP VERIFICATION"

    CGROUP="/sys/fs/cgroup/linux_monitor_${TEST_PID}"

    if sudo test -d "$CGROUP"; then

        echo "--- CPU QUOTA ---"
        sudo cat "$CGROUP/cpu.max"

        echo
        echo "--- CGROUP MEMBERSHIP ---"
        sudo cat "$CGROUP/cgroup.procs"

        echo
        echo "--- CPU THROTTLING STATISTICS ---"
        sudo cat "$CGROUP/cpu.stat"

        echo
        echo "--- PROCESS STATUS ---"
        ps -p "$TEST_PID" -o pid,stat,comm,%cpu

    else
        echo "Test cgroup was not found."
        echo "Check the CPU control module and its output."
    fi

    pause

    kill "$TEST_PID" 2>/dev/null || true
    wait "$TEST_PID" 2>/dev/null || true
    trap - EXIT

    echo
    echo "Temporary CPU test process stopped."

else
    echo "Resource control module not found."
fi

pause

# ==========================================
# 6. DUPLICATE PREVENTION
# ==========================================

line "6. DUPLICATE CPU LIMIT PREVENTION"

echo "Existing Linux Monitor cgroups:"

sudo find /sys/fs/cgroup -maxdepth 1 \
    -type d -name 'linux_monitor_*' -print

echo
echo "The resource control module checks existing"
echo "cgroup memberships before creating another group."

pause

# ==========================================
# 7. AUTOMATIC CGROUP CLEANUP
# ==========================================

line "7. AUTOMATIC CGROUP CLEANUP"

echo "--- CLEANUP TIMER ---"
systemctl is-active linux-monitor-cleanup.timer

echo
echo "--- TIMER CONFIGURATION ---"
systemctl status linux-monitor-cleanup.timer --no-pager

echo
echo "--- CLEANUP SERVICE RESULT ---"
systemctl show linux-monitor-cleanup.service \
    -p Result -p ExecMainStatus

echo
echo "--- RECENT CLEANUP LOGS ---"
journalctl -u linux-monitor-cleanup.service \
    -n 8 --no-pager

pause

# ==========================================
# 8. SYSTEMD SERVICE VERIFICATION
# ==========================================

line "8. SYSTEMD SERVICE CONFIGURATION"

echo "--- MAIN MONITOR SERVICE ---"
systemctl status linux-system-monitor.service --no-pager

echo
echo "--- BOOT ENABLEMENT ---"
systemctl is-enabled linux-system-monitor.service

echo
echo "--- CLEANUP TIMER ENABLEMENT ---"
systemctl is-enabled linux-monitor-cleanup.timer

pause

# ==========================================
# 9. AUTOMATIC RESTART CONFIGURATION
# ==========================================

line "9. AUTOMATIC SERVICE RESTART CONFIGURATION"

echo "--- RESTART POLICY ---"
systemctl show linux-system-monitor.service \
    -p Restart -p RestartUSec -p NRestarts

echo
echo "--- CURRENT SERVICE STATUS ---"
systemctl is-active linux-system-monitor.service

echo
echo "--- RECENT SERVICE EVENTS ---"
journalctl -u linux-system-monitor.service \
    -n 12 --no-pager

echo
echo "Note: This section verifies recovery configuration."
echo "It does not deliberately terminate the service."

pause

# ==========================================
# 10. CSV REPORTS AND LOGS
# ==========================================

line "10. CSV PERFORMANCE REPORT GENERATION"

echo "--- GENERATED CSV REPORTS ---"

find reports -maxdepth 1 -type f -name '*.csv' -printf '%f\n'

for file in reports/*.csv; do
    [[ -f "$file" ]] || continue

    echo
    echo "--- REPORT: $file ---"
    head -n 4 "$file"
done

echo
echo "--- MONITORING LOGS ---"
tail -n 12 logs/monitor.log

echo
echo "--- SERVICE LOGS ---"
tail -n 12 logs/service.log

pause

# ==========================================
# FINAL VERIFICATION
# ==========================================

line "FINAL PROJECT VERIFICATION"

echo "1. Monitor Service:"
systemctl is-active linux-system-monitor.service

echo
echo "2. Cleanup Timer:"
systemctl is-active linux-monitor-cleanup.timer

echo
echo "3. CPU Controller:"
if [[ -r /sys/fs/cgroup/cgroup.controllers ]]; then
    grep -o 'cpu' /sys/fs/cgroup/cgroup.controllers || true
fi

echo
echo "4. Project Modules:"
find modules -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "5. CSV Reports:"
find reports -maxdepth 1 -type f -name '*.csv' | wc -l

line "LINUX SYSTEM MONITOR DEMONSTRATION COMPLETED"

echo "All demonstration sections have been executed."
echo "Review any ERROR messages before presenting the results."

