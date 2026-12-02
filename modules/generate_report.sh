
#!/bin/bash

# SYSTEM PERFORMANCE REPORT GENERATOR

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT_DIR="$BASE_DIR/reports"

mkdir -p "$REPORT_DIR"

TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
REPORT_FILE="$REPORT_DIR/performance_$TIMESTAMP.csv"

# Read CPU statistics
read_cpu() {
    awk '/^cpu / {
        idle=$5
        total=0
        for(i=2;i<=NF;i++) total+=$i
        print total, idle
    }' /proc/stat
}

# Calculate CPU usage
CPU1=$(read_cpu)
sleep 1
CPU2=$(read_cpu)

CPU_USAGE=$(awk -v a="$CPU1" -v b="$CPU2" 'BEGIN {
    split(a,x," ")
    split(b,y," ")
    total=y[1]-x[1]
    idle=y[2]-x[2]
    if(total>0) printf "%.2f",100*(total-idle)/total
    else print "0.00"
}')

# RAM usage
RAM_USAGE=$(awk '
/MemTotal/ {total=$2}
/MemAvailable/ {available=$2}
END {
    if(total>0)
        printf "%.2f",100*(total-available)/total
}' /proc/meminfo)

# Disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# System load
LOAD=$(awk '{print $1}' /proc/loadavg)

# Network traffic totals
read_network() {
    awk -F '[: ]+' '
    NR>2 && $2!="lo" {
        rx+=$3
        tx+=$11
    }
    END {
        printf "%.2f,%.2f",rx/1048576,tx/1048576
    }' /proc/net/dev
}

NETWORK=$(read_network)

RX=$(echo "$NETWORK" | cut -d, -f1)
TX=$(echo "$NETWORK" | cut -d, -f2)

# Generate CSV report
echo "Timestamp,CPU_Percent,RAM_Percent,Disk_Percent,Load_Average,Received_MB,Transmitted_MB" > "$REPORT_FILE"

echo "$(date '+%Y-%m-%d %H:%M:%S'),$CPU_USAGE,$RAM_USAGE,$DISK_USAGE,$LOAD,$RX,$TX" >> "$REPORT_FILE"

echo
echo "=========================================="
echo "       PERFORMANCE REPORT"
echo "=========================================="

echo "CPU Usage       : $CPU_USAGE%"
echo "RAM Usage       : $RAM_USAGE%"
echo "Disk Usage      : $DISK_USAGE%"
echo "System Load     : $LOAD"
echo "Network Received: $RX MB"
echo "Network Sent    : $TX MB"

echo
echo "Report saved:"
echo "$REPORT_FILE"

echo "=========================================="
