#!/bin/bash

# синхронизация папок через rsync

if [ $# -lt 3 ]; then
    echo "Использование: $0 <локальная_папка> <user@server> <удаленная_папка>"
    echo "Пример: $0 /home/user/docs user@server.com /backup/docs"
    exit 1
fi

LOCAL_DIR=$1
REMOTE=$2
REMOTE_DIR=$3

# парсим адрес для поддержки порта (user@host:port)
if [[ "$REMOTE" =~ :([0-9]+)$ ]]; then
    PORT="${BASH_REMATCH[1]}"
    REMOTE_HOST="${REMOTE%:*}"
    RSYNC_OPTS="-e 'ssh -p $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'"
    SSH_OPTS="-p $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
else
    REMOTE_HOST="$REMOTE"
    RSYNC_OPTS="-e 'ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'"
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
fi

echo "Синхронизация $LOCAL_DIR с $REMOTE:$REMOTE_DIR"

# синхронизируем с удаленным сервером
# -a = archive mode (сохраняет права, время и т.д.)
# -v = verbose
# -z = сжатие при передаче
# --delete = удаляет файлы которых нет в источнике
# --exclude = исключает файлы по маске

eval rsync -avz $RSYNC_OPTS \
    --delete \
    --exclude '*.tmp' \
    --exclude '*.log' \
    --exclude '.git/' \
    "$LOCAL_DIR/" \
    "${REMOTE_HOST}:${REMOTE_DIR}/"

if [ $? -eq 0 ]; then
    echo "✓ Синхронизация завершена успешно"
    
    # показываем статистику
    echo ""
    echo "Проверка размера на удаленном сервере:"
    ssh $SSH_OPTS "$REMOTE_HOST" "du -sh ${REMOTE_DIR}"
else
    echo "✗ Ошибка при синхронизации"
    exit 1
fi

