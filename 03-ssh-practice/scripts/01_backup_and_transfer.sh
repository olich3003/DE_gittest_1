#!/bin/bash

# резервное копирование и передача по SSH

if [ $# -lt 3 ]; then
    echo "Использование: $0 <директория> <user@server> <путь_на_сервере>"
    echo "Пример: $0 /home/user/docs user@server.com /backups"
    exit 1
fi

SOURCE_DIR=$1
REMOTE=$2
REMOTE_PATH=$3

# парсим адрес для поддержки порта (user@host:port)
if [[ "$REMOTE" =~ :([0-9]+)$ ]]; then
    PORT="${BASH_REMATCH[1]}"
    REMOTE_HOST="${REMOTE%:*}"
    SSH_OPTS="-p $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
    SCP_OPTS="-P $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
else
    REMOTE_HOST="$REMOTE"
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
    SCP_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
fi

# создаем имя архива с датой
DATE=$(date +%Y%m%d_%H%M%S)
ARCHIVE_NAME="backup_${DATE}.tar.gz"

echo "Создание архива из $SOURCE_DIR..."
tar -czf "/tmp/$ARCHIVE_NAME" "$SOURCE_DIR"

if [ $? -eq 0 ]; then
    echo "Архив создан: $ARCHIVE_NAME"
    
    echo "Отправка на удаленный сервер $REMOTE..."
    scp $SCP_OPTS "/tmp/$ARCHIVE_NAME" "${REMOTE_HOST}:${REMOTE_PATH}/"
    
    if [ $? -eq 0 ]; then
        echo "Backup успешно отправлен!"
        rm "/tmp/$ARCHIVE_NAME"
        
        # удаляем старые backup'ы (старше 30 дней)
        echo "Удаление старых backup'ов на сервере..."
        ssh $SSH_OPTS "$REMOTE_HOST" "find ${REMOTE_PATH} -name 'backup_*.tar.gz' -mtime +30 -delete"
    else
        echo "Ошибка при отправке на сервер"
        exit 1
    fi
else
    echo "Ошибка при создании архива"
    exit 1
fi

echo "Готово!"

