
#!/bin/bash

# Process Identification Module

show_cpu_processes() {
    echo
    echo "========== TOP CPU CONSUMING PROCESSES =========="

    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 11
}

show_memory_processes() {
    echo
    echo "========== TOP RAM CONSUMING PROCESSES =========="

    ps -eo pid,comm,%mem,%cpu --sort=-%mem | head -n 11
}

show_process_details() {
    local pid="$1"

    if [[ ! "$pid" =~ ^[0-9]+$ ]] || [[ ! -d "/proc/$pid" ]]; then
        echo "Invalid PID or process no longer exists."
        return 1
    fi

    echo
    echo "========== PROCESS DETAILS =========="

    ps -p "$pid" -o pid,ppid,user,comm,%cpu,%mem,stat
}

show_cpu_processes
show_memory_processes
