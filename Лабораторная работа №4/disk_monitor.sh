#!/bin/bash
# Мониторинг заполнения диска: при достижении 80% выводит предупреждение
# Использование: disk_monitor.sh [порог в %]   (по умолчанию 80)
THRESHOLD=${1:-80}
MOUNT="/mnt/storage"
LOG="/var/log/disk-monitor.log"

USAGE=$(df -P "$MOUNT" | awk 'NR==2 {gsub("%","",$5); print $5}')

if [ -z "$USAGE" ]; then
    echo "Ошибка: не удалось определить заполнение $MOUNT" >&2
    exit 1
fi

if [ "$USAGE" -ge "$THRESHOLD" ]; then
    MSG="ВНИМАНИЕ: диск $MOUNT заполнен на ${USAGE}% (порог ${THRESHOLD}%)"
    echo "$(date '+%Y-%m-%d %H:%M:%S') $MSG" >> "$LOG"
    logger -t disk-monitor "$MSG"
    [ -x /usr/bin/wall ] && echo "$MSG" | wall 2>/dev/null || true
    echo "$MSG"
    exit 1
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') OK: $MOUNT заполнен на ${USAGE}%"
fi
