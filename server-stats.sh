#!/bin/bash

echo "======================================"
echo "       SERVER PERFORMANCE STATS"
echo "======================================"

echo "Date: $(date)"
echo "Hostname: $(hostname)"

echo
echo "---------- CPU USAGE ----------"
top -bn2 -d 0.5 | awk '/Cpu\(s\)/ {idle=$8} END {
    printf "CPU Usage: %.1f%%\n", 100 - idle
}'

echo
echo "---------- MEMORY USAGE ----------"

free -m | awk '/Mem:/ {
    used=$3
    total=$2
    free=$7
    percentage=(used/total)*100

    printf "Total Memory: %d MB\n", total
    printf "Used Memory:  %d MB\n", used
    printf "Free Memory:  %d MB\n", free
    printf "Memory Usage: %.2f%%\n", percentage
}'

echo
echo "---------- DISK USAGE ----------"

df -h / | awk 'NR==2 {
    printf "Total Disk: %s\n", $2
    printf "Used Disk:  %s\n", $3
    printf "Free Disk:  %s\n", $4
    printf "Disk Usage: %s\n", $5
}'

echo
echo "---------- TOP 5 PROCESSES BY CPU ----------"

ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo
echo "---------- TOP 5 PROCESSES BY MEMORY ----------"

ps -eo pid,user,comm,%cpu,%mem --sort=-%mem | head -n 6

echo
echo "---------- SYSTEM INFORMATION ----------"
echo "OS Version: $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')"
echo "Uptime: $(uptime -p)"
echo "Load Average: $(awk '{print $1, $2, $3}' /proc/loadavg)"
echo "Logged-in Users: $(who | wc -l)"

# Failed login attempts
if [ -r /var/log/auth.log ]; then
    failed_logins=$(grep -c "Failed password" /var/log/auth.log)
elif command -v journalctl >/dev/null 2>&1; then
    failed_logins=$(journalctl --since today 2>/dev/null |
        grep -c "Failed password")
else
    failed_logins="Unavailable"
fi

echo "Failed Login Attempts Today: $failed_logins"

echo
echo "======================================"
echo "          ANALYSIS COMPLETED"
echo "======================================"
