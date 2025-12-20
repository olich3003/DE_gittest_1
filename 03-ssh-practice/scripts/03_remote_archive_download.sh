#!/bin/bash

# архивирование на удаленном сервере и скачивание

if [ $# -lt 2 ]; then
    echo "Использование: $0 <user@server> <путь_к_папке>"
    echo "Пример: $0 user@server.com /var/www/html"
    exit 1
fi

REMOTE=$1
REMOTE_DIR=$2
LOCAL_DIR=${3:-.}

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

DATE=$(date +%Y%m%d_%H%M%S)
ARCHIVE_NAME="archive_${DATE}.tar.gz"

echo "Создание архива на удаленном сервере..."
ssh $SSH_OPTS "$REMOTE_HOST" "tar -czf /tmp/${ARCHIVE_NAME} ${REMOTE_DIR}"

if [ $? -eq 0 ]; then
    echo "Архив создан на сервере"
    
    echo "Скачивание архива..."
    scp $SCP_OPTS "${REMOTE_HOST}:/tmp/${ARCHIVE_NAME}" "$LOCAL_DIR/"
    
    if [ $? -eq 0 ]; then
        echo "Архив скачан: $LOCAL_DIR/$ARCHIVE_NAME"
        
        # удаляем архив с сервера
        echo "Удаление временного файла на сервере..."
        ssh $SSH_OPTS "$REMOTE_HOST" "rm /tmp/${ARCHIVE_NAME}"
        
        # разархивируем локально
        read -p "Разархивировать сейчас? (y/n): " answer
        if [ "$answer" = "y" ]; then
            tar -xzf "$LOCAL_DIR/$ARCHIVE_NAME" -C "$LOCAL_DIR"
            echo "Разархивировано в $LOCAL_DIR"
        fi
    else
        echo "Ошибка при скачивании"
        exit 1
    fi
else
    echo "Ошибка при создании архива на сервере"
    exit 1
fi

echo "Готово!"

