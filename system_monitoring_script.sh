#!/bin/bash

DISK_THRESHOLD=80
MEM_THRESHOLD=80
LOG_FILE="system_monitor.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
RECIPIENT_EMAIL="your-mail-id"
EMAIL_BODY=""

log() {
    local str="$1"
    EMAIL_BODY+="${str}"'\n'
    echo -e "$str"
    if [ -n "$LOG_FILE" ]; then
        echo -e "$str" >> "$LOG_FILE"
    fi
}

log "============SYSTEM HEALTH CHECK ${TIMESTAMP}============"

DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    log "[ALERT] Disk usage is high: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
else
    log "[OK] Disk usage is normal: ${DISK_USAGE}%"
fi


MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')

if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    log "[ALERT] Memory usage is high: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD})"
else
    log "[OK] Memory usage is normal: ${MEM_USAGE}%"
fi

log "===Top 10 memory consuming process==="
TOP_MEM=$(ps -eo pid,comm,%mem,%cpu --sort=-%mem | head -n 11)
log "$TOP_MEM"

log "===Top 10 cpu consuming process==="
TOP_CPU=$(ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 11)
log "$TOP_CPU"

log "====================${TIMESTAMP}======================"

if [[ "$MEM_USAGE" -gt "$MEM_THRESHOLD" || "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]]; then
    if echo -e "$EMAIL_BODY" | mail -s "SYSTEM HEALTH ALERT" "$RECIPIENT_EMAIL";
    log "${TIMESTAMP} --- MAIL SEND SUCCESSFULLY"
    else 
    log "${TIMESTAMP} --- [ERROR] Failed to send alert email."
    fi
fi
