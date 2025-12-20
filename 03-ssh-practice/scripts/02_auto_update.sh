#!/bin/bash

# автоматическое обновление удаленного сервера

if [ $# -lt 1 ]; then
    echo "Использование: $0 <user@server>"
    echo "Пример: $0 user@server.com"
    exit 1
fi

REMOTE=$1

# парсим адрес для поддержки порта (user@host:port)
if [[ "$REMOTE" =~ :([0-9]+)$ ]]; then
    PORT="${BASH_REMATCH[1]}"
    REMOTE_HOST="${REMOTE%:*}"
    SSH_OPTS="-p $PORT -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
else
    REMOTE_HOST="$REMOTE"
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
fi

echo "Подключение к $REMOTE..."

# проверяем доступность сервера
if ! ssh $SSH_OPTS -o ConnectTimeout=5 "$REMOTE_HOST" "echo 'OK'" > /dev/null 2>&1; then
    echo "Ошибка: не удалось подключиться к $REMOTE"
    exit 1
fi

echo "Обновление списка пакетов..."
ssh $SSH_OPTS "$REMOTE_HOST" "sudo apt update"

echo "Проверка доступных обновлений..."
UPDATES=$(ssh $SSH_OPTS "$REMOTE_HOST" "apt list --upgradable 2>/dev/null | wc -l")
echo "Доступно обновлений: $((UPDATES-1))"

if [ $UPDATES -gt 1 ]; then
    echo "Установка обновлений..."
    ssh $SSH_OPTS "$REMOTE_HOST" "sudo apt upgrade -y"
    
    echo "Очистка старых пакетов..."
    ssh $SSH_OPTS "$REMOTE_HOST" "sudo apt autoremove -y"
    
    # проверяем нужна ли перезагрузка
    if ssh $SSH_OPTS "$REMOTE_HOST" "[ -f /var/run/reboot-required ]"; then
        echo "ВНИМАНИЕ: Требуется перезагрузка сервера"
        read -p "Перезагрузить сейчас? (y/n): " answer
        if [ "$answer" = "y" ]; then
            echo "Перезагрузка сервера..."
            ssh $SSH_OPTS "$REMOTE_HOST" "sudo reboot"
        fi
    fi
else
    echo "Все пакеты уже обновлены"
fi

echo "Готово!"

