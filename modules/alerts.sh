
#!/bin/bash

# Alert and threshold module

source "$(dirname "${BASH_SOURCE[0]}")/../config/thresholds.conf"

check_threshold() {
    local resource="$1"
    local usage="$2"
    local warning="$3"
    local high="$4"
    local critical="$5"

    if awk -v u="$usage" -v c="$critical" 'BEGIN {exit !(u >= c)}'; then
        echo "CRITICAL"
    elif awk -v u="$usage" -v h="$high" 'BEGIN {exit !(u >= h)}'; then
        echo "HIGH"
    elif awk -v u="$usage" -v w="$warning" 'BEGIN {exit !(u >= w)}'; then
        echo "WARNING"
    else
        echo "NORMAL"
    fi
}

show_alerts() {
    local cpu="$1"
    local ram="$2"
    local disk="$3"

    echo
    echo "========== RESOURCE STATUS =========="

    for resource in CPU RAM DISK; do
        case "$resource" in
            CPU)
                usage="$cpu"
                warning="$CPU_WARNING"
                high="$CPU_HIGH"
                critical="$CPU_CRITICAL"
                ;;
            RAM)
                usage="$ram"
                warning="$RAM_WARNING"
                high="$RAM_HIGH"
                critical="$RAM_CRITICAL"
                ;;
            DISK)
                usage="$disk"
                warning="$DISK_WARNING"
                high="$DISK_HIGH"
                critical="$DISK_CRITICAL"
                ;;
        esac

        status=$(check_threshold "$resource" "$usage" \
            "$warning" "$high" "$critical")

        printf "%-8s : %-10s (%s%%)\n" \
            "$resource" "$status" "$usage"

        if [[ "$status" != "NORMAL" ]]; then
            echo "ALERT: $resource usage is $status"
        fi
    done

    echo "======================================"
}
