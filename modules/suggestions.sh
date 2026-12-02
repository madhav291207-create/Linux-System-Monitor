#!/bin/bash

# Suggestion Engine

suggest_cpu_action() {
    local pid="$1"
    local name="$2"
    local usage="$3"

    echo
    echo "CPU RESOURCE SUGGESTION"
    echo "-----------------------"
    echo "Process : $name"
    echo "PID     : $pid"
    echo "CPU     : ${usage}%"

    if awk -v u="$usage" 'BEGIN {exit !(u >= 90)}'; then
        echo "Status  : CRITICAL"
        echo "Action  : Consider applying a CPU limit or stopping the process."
    elif awk -v u="$usage" 'BEGIN {exit !(u >= 80)}'; then
        echo "Status  : HIGH"
        echo "Action  : Consider applying a CPU limit."
    else
        echo "Status  : NORMAL"
        echo "Action  : No corrective action required."
    fi
}

suggest_memory_action() {
    local pid="$1"
    local name="$2"
    local usage="$3"

    echo
    echo "MEMORY RESOURCE SUGGESTION"
    echo "--------------------------"
    echo "Process : $name"
    echo "PID     : $pid"
    echo "RAM     : ${usage}%"

    if awk -v u="$usage" 'BEGIN {exit !(u >= 90)}'; then
        echo "Status  : CRITICAL"
        echo "Action  : Consider closing or restricting the process."
    elif awk -v u="$usage" 'BEGIN {exit !(u >= 80)}'; then
        echo "Status  : HIGH"
        echo "Action  : Investigate this process and reduce unnecessary usage."
    else
        echo "Status  : NORMAL"
        echo "Action  : No corrective action required."
    fi
}
