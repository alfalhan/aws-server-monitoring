#!/bin/bash

source /home/ubuntu/.monitor.env

STATE_FILE="/tmp/server_alert_state"
HOSTNAME_LABEL="ubuntu-apps (AWS EC2)"
DISK_THRESHOLD=85
RAM_THRESHOLD=90
CONTAINERS=("reverse_proxy" "web_porto" "tele_bot")

ALERTS=""

for container in "${CONTAINERS[@]}"; do
    STATUS=$(docker inspect -f '{{.State.Status}}' "$container" 2>/dev/null || echo "not_found")
    if [ "$STATUS" != "running" ]; then
        ALERTS+="• Container *${container}* mati (status: \`${STATUS}\`)\n"
    fi
done

DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    ALERTS+="• Penyimpanan Disk hampir penuh: *${DISK_USAGE}%* (batas ${DISK_THRESHOLD}%)\n"
fi

RAM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ "$RAM_USAGE" -ge "$RAM_THRESHOLD" ]; then
    ALERTS+="• Penggunaan RAM tinggi: *${RAM_USAGE}%* (batas ${RAM_THRESHOLD}%)\n"
fi

send_telegram() {
    local message="$1"
    curl -s -X POST "https://api.telegram.org/bot${TG_BOT_TOKEN}/sendMessage" \
        -d chat_id="${TG_CHAT_ID}" \
        -d parse_mode="Markdown" \
        -d text="$(echo -e "$message")" > /dev/null
}

if [ -n "$ALERTS" ]; then
    CURRENT_HASH=$(echo -e "$ALERTS" | md5sum | awk '{print $1}')
    PREV_HASH=$(cat "$STATE_FILE" 2>/dev/null || echo "")

    if [ "$CURRENT_HASH" != "$PREV_HASH" ]; then
        MSG="🚨 *ALERT SERVER: ${HOSTNAME_LABEL}*\n\n${ALERTS}\n🕒 Waktu: $(date '+%Y-%m-%d %H:%M:%S UTC')"
        send_telegram "$MSG"
        echo "$CURRENT_HASH" > "$STATE_FILE"
    fi
else
    if [ -f "$STATE_FILE" ]; then
        MSG="✅ *RESOLVED: ${HOSTNAME_LABEL}*\n\nSeluruh container, disk (${DISK_USAGE}%), dan RAM (${RAM_USAGE}%) telah kembali normal.\n🕒 Waktu: $(date '+%Y-%m-%d %H:%M:%S UTC')"
        send_telegram "$MSG"
        rm -f "$STATE_FILE"
    fi
fi
