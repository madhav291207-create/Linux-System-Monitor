#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$BASE_DIR/logs"

clear

echo "=========================================="
echo "       LINUX SYSTEM MONITORING TOOL"
echo "=========================================="

echo
echo "Starting monitoring engine..."
sleep 1

bash "$BASE_DIR/modules/monitor.sh"

echo
echo "Main execution completed."
echo "=========================================="
