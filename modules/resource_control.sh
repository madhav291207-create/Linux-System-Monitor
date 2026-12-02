
#!/usr/bin/env bash

# Safely apply CPU limits using Linux cgroups v2.

run_root() {
    if [[ "$EUID" -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

limit_process() {
    local pid="${1:-}"
    local cpu_percent="${2:-}"

    local cgroup_root="/sys/fs/cgroup"
    local group="linux_monitor_${pid}"
    local dir="${cgroup_root}/${group}"
    local quota
    local actual_quota
    local actual_period
    local existing

    # Validate PID.
    if [[ ! "$pid" =~ ^[1-9][0-9]*$ ]]; then
        echo "[ERROR] Invalid PID."
        return 1
    fi

    # Validate CPU percentage.
    if [[ ! "$cpu_percent" =~ ^([1-9]|[1-9][0-9]|100)$ ]]; then
        echo "[ERROR] CPU limit must be an integer from 1 to 100."
        return 1
    fi

    # Verify process exists.
    if [[ ! -d "/proc/$pid" ]]; then
        echo "[INFO] Process $pid no longer exists."
        return 1
    fi

    # Verify cgroup v2.
    if [[ ! -f "$cgroup_root/cgroup.controllers" ]]; then
        echo "[ERROR] Cgroups v2 is unavailable."
        return 1
    fi

    # Verify CPU controller availability and activation.
    if ! grep -qw cpu "$cgroup_root/cgroup.controllers" ||
       ! grep -qw cpu "$cgroup_root/cgroup.subtree_control"; then
        echo "[ERROR] CPU controller is not enabled."
        return 1
    fi

    # Prevent duplicate CPU limiting.
    for existing in "$cgroup_root"/linux_monitor_*; do
        [[ -d "$existing" ]] || continue
        [[ -r "$existing/cgroup.procs" ]] || continue

        if grep -Fxq -- "$pid" "$existing/cgroup.procs"; then
            echo "[INFO] PID $pid is already in a project cgroup."
            return 0
        fi
    done

    # Prevent reuse of an existing PID-specific cgroup.
    if [[ -e "$dir" ]]; then
        echo "[ERROR] Target cgroup already exists: $dir"
        return 1
    fi

    # Calculate CPU quota.
    # Example: 20% = 20000 / 100000.
    quota=$((cpu_percent * 1000))

    # Create PID-specific cgroup.
    if ! run_root mkdir "$dir"; then
        echo "[ERROR] Cannot create cgroup."
        return 1
    fi

    # Configure CPU quota before moving the process.
    if ! printf '%s %s\n' "$quota" 100000 |
        run_root tee "$dir/cpu.max" >/dev/null; then

        echo "[ERROR] Cannot configure CPU limit."
        run_root rmdir "$dir" 2>/dev/null || true
        return 1
    fi

    # Verify configured quota.
    if ! read -r actual_quota actual_period < "$dir/cpu.max" ||
       [[ "$actual_quota" != "$quota" ]] ||
       [[ "$actual_period" != "100000" ]]; then

        echo "[ERROR] CPU quota verification failed."
        run_root rmdir "$dir" 2>/dev/null || true
        return 1
    fi

    # Recheck process immediately before moving it.
    if [[ ! -d "/proc/$pid" ]]; then
        echo "[INFO] Process exited before resource control."
        run_root rmdir "$dir" 2>/dev/null || true
        return 1
    fi

    # Move process into its CPU control group.
    if ! printf '%s\n' "$pid" |
        run_root tee "$dir/cgroup.procs" >/dev/null; then

        echo "[ERROR] Process could not be moved."
        run_root rmdir "$dir" 2>/dev/null || true
        return 1
    fi

    # Verify actual cgroup membership.
    if ! grep -Fxq -- "$pid" "$dir/cgroup.procs"; then
        echo "[ERROR] Process membership verification failed."
        return 1
    fi

    # Display successful resource-control information.
    echo "[SUCCESS] CPU limit applied."
    echo "PID: $pid"
    echo "CPU limit: ${cpu_percent}%"
    echo "CPU quota: $actual_quota $actual_period"
    echo "Cgroup: $dir"

    return 0
}
