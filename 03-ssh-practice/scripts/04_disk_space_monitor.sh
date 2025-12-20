#!/bin/bash

# мониторинг свободного места на диске

if [ $# -lt 1 ]; then
    echo "Использование: $0 <user@server> [порог_%]"
    echo "Пример: $0 user@server.com 80"
    exit 1
fi

REMOTE=$1
THRESHOLD=${2:-80}

# парсим адрес для поддержки порта (user@host:port)
if [[ "$REMOTE" =~ :([0-9]+)$ ]]; then
    PORT="${BASH_REMATCH[1]}"
    REMOTE_HOST="${REMOTE%:*}"
    SSH_OPTS="-p $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
else
    REMOTE_HOST="$REMOTE"
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
fi

echo "Проверка свободного места на $REMOTE..."

# получаем использование диска
USAGE=$(ssh $SSH_OPTS "$REMOTE_HOST" "df -h / | awk 'NR==2 {print \$5}' | sed 's/%//'")

if [ $? -ne 0 ]; then
    echo "Ошибка при подключении к серверу"
    exit 1
fi

echo "Использование диска: ${USAGE}%"

if [ "$USAGE" -gt "$THRESHOLD" ]; then
    echo "⚠️  ВНИМАНИЕ: Диск заполнен больше чем на ${THRESHOLD}%!"
    
    echo ""
    echo "Топ-10 самых больших директорий:"
    ssh $SSH_OPTS "$REMOTE_HOST" "du -h / 2>/dev/null | sort -rh | head -10"
    
    # отправляем уведомление (можно настроить email или telegram)
    echo ""
    echo "Рекомендуется очистить место на диске"
else
    echo "✓ Место на диске в норме"
fi

echo ""
echo "Детальная информация:"
ssh $SSH_OPTS "$REMOTE_HOST" "df -h"

