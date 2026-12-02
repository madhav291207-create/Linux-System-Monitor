#!/bin/bash
# Enable reliable pipeline error reporting.
set -o pipefail

CPU_THRESHOLD=80
CPU_LIMIT=20
CHECK_INTERVAL=3

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$BASE_DIR/../logs/monitor.log"

source "$BASE_DIR/resource_control.sh"

mkdir -p "$(dirname "$LOG_FILE")"

log_message() {
    echo "[$(date '+%F %T')] $1" | tee -a "$LOG_FILE"
}

if [[ $EUID -ne 0 ]]; then
    echo "Run using: sudo bash modules/auto_monitor.sh"
    exit 1
fi

echo "===================================="
echo "     AUTOMATIC RESOURCE MONITOR"
echo "===================================="

while true; do

    while read -r pid cpu; do

        [[ "$pid" =~ ^[0-9]+$ ]] || continue
        [[ -d "/proc/$pid" ]] || continue

        cpu_int="${cpu%.*}"

        if (( cpu_int > CPU_THRESHOLD )); then

            log_message "[WARNING] High CPU detected!"
            log_message "PID: $pid"
            log_message "CPU Usage: ${cpu}%"

            if limit_process "$pid" "$CPU_LIMIT" 2>&1 | tee -a "$LOG_FILE"; then
    log_message "[INFO] CPU control completed for PID $pid."
else
    rc=$?
    log_message "[ERROR] CPU control failed for PID $pid (exit code: $rc)."
fi

        fi

    done < <(ps -eo pid,pcpu --no-headers --sort=-pcpu)

    sleep "$CHECK_INTERVAL"

done
