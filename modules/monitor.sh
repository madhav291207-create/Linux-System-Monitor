#!/bin/bash
#!/bin/bash

# Linux System Monitoring Tool
# Phase 2: Basic Monitoring Engine

# Check CPU usage
get_cpu_usage() {
    read -r total1 idle1 < <(awk '/^cpu / {
        total=0
        for(i=2;i<=NF;i++) total+=$i
        print total, $5+$6
    }' /proc/stat)

    sleep 1

    read -r total2 idle2 < <(awk '/^cpu / {
        total=0
        for(i=2;i<=NF;i++) total+=$i
        print total, $5+$6
    }' /proc/stat)

    awk -v t1="$total1" -v t2="$total2" \
        -v i1="$idle1" -v i2="$idle2" \
        'BEGIN {
            if(t2>t1)
                printf "%.2f", 100*(1-(i2-i1)/(t2-t1))
            else
                print "0.00"
        }'
}

# Check RAM usage
get_ram_usage() {
    awk '
    /MemTotal:/ {total=$2}
    /MemAvailable:/ {available=$2}
    END {
        if(total>0)
            printf "%.2f", 100*(total-available)/total
    }' /proc/meminfo
}

# Check disk usage
get_disk_usage() {
    df -P / | awk 'NR==2 {
        gsub("%","",$5)
        print $5
    }'
}

# Check system load
get_system_load() {
    awk '{print $1, $2, $3}' /proc/loadavg
}

# Check disk I/O statistics
get_disk_io() {
    if command -v iostat >/dev/null 2>&1; then
        iostat -y -dx 1 1
    else
        echo "iostat is not installed"
    fi
}

# Check network traffic totals
get_network_usage() {
    awk -F'[: ]+' '
    NR>2 && $2 != "lo" {
        rx += $3
        tx += $11
    }
    END {
        printf "Received: %.2f MB | Transmitted: %.2f MB\n",
        rx/1048576, tx/1048576
    }' /proc/net/dev
}

# Main monitoring display
clear

echo "=========================================="
echo "    LINUX SYSTEM MONITORING TOOL"
echo "=========================================="

echo
echo "Collecting system information..."
echo

CPU=$(get_cpu_usage)
RAM=$(get_ram_usage)
DISK=$(get_disk_usage)
LOAD=$(get_system_load)
source "$(dirname "$0")/alerts.sh"

show_alerts "$CPU" "$RAM" "$DISK"

echo "--------------- SYSTEM METRICS ------------"
echo
echo "CPU Usage       : ${CPU}%"
echo "RAM Usage       : ${RAM}%"
echo "Disk Usage      : ${DISK}%"
echo "System Load     : ${LOAD}"

echo
echo "--------------- NETWORK METRICS -----------"
get_network_usage

echo
echo "--------------- DISK I/O ------------------"
get_disk_io

echo
echo "=========================================="
echo "         MONITORING COMPLETED"
echo "=========================================="
