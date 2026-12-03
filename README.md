# Linux System Monitor

A Linux-based system monitoring and CPU control project developed using Bash scripting and Linux cgroups v2.

## Project Overview

The Linux System Monitor is designed to monitor system resources, track CPU usage, manage high CPU-consuming processes, and generate performance reports.

The project uses Bash scripts and Linux system utilities to provide basic system monitoring and resource management.

## Features

- CPU usage monitoring
- RAM and disk usage monitoring
- Process monitoring
- Automatic CPU threshold detection
- CPU throttling using cgroups v2
- Automatic cleanup of empty control groups
- Systemd service management and crash recovery
- CSV performance report generation
- Monitoring logs and alerts

## Technologies Used

- Linux (Kali Linux)
- Bash Shell Scripting
- Linux cgroups v2
- systemd
- CSV
- Git and GitHub

## Project Structure

```text
Linux-System-Monitor/
├── config/
│   └── thresholds.conf
├── modules/
│   ├── alerts.sh
│   ├── auto_monitor.sh
│   ├── generate_report.sh
│   ├── monitor.sh
│   ├── process.sh
│   ├── process_report.sh
│   ├── resource_control.sh
│   └── suggestions.sh
├── services/
│   ├── linux-system-monitor.service
│   ├── linux-monitor-cleanup.service
│   └── linux-monitor-cleanup.timer
├── test/
│   └── cpu_load_test.sh
├── cpu_test.sh
├── main.sh
└── showcase.sh
```

## Requirements

- Linux operating system
- Bash
- systemd
- cgroups v2
- Git

## How to Run

Clone the repository:

```bash
git clone https://github.com/madhav291207-create/Linux-System-Monitor.git
```

Navigate to the project directory:

```bash
cd Linux-System-Monitor
```

Give execution permission:

```bash
chmod +x main.sh showcase.sh cpu_test.sh
```

Run the project:

```bash
./main.sh
```

Run the demonstration:

```bash
./showcase.sh
```

Some resource-control and systemd features may require sudo privileges and appropriate cgroups v2 configuration.

## Project Demonstrations

The project demonstrates:

1. Project directory and structure
2. System resource monitoring
3. Automatic crash recovery
4. CPU threshold monitoring
5. CPU throttling using cgroups v2
6. Automatic cleanup of empty control groups
7. CSV performance report generation
8. System monitoring logs

## Author

**Developed by:**
- Madhav Bhardwaj
- Vansh Nagar

**GitHub:** [madhav291207-create](https://github.com/madhav291207-create)

## License

This project is developed for educational purposes.
