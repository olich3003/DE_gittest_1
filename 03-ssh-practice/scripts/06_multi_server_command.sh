#!/bin/bash

# выполнение команды на нескольких серверах

if [ $# -lt 1 ]; then
    echo "Использование: $0 <команда> [файл_со_списком_серверов]"
    echo "Пример: $0 'uptime' servers.txt"
    exit 1
fi

COMMAND=$1
SERVERS_FILE=${2:-"../servers.txt"}

if [ ! -f "$SERVERS_FILE" ]; then
    echo "Ошибка: файл $SERVERS_FILE не найден"
    exit 1
fi

echo "Выполнение команды на серверах: $COMMAND"
echo "=========================================="

# читаем список серверов и выполняем команду на каждом
while IFS= read -r server; do
    # пропускаем пустые строки и комментарии
    [[ -z "$server" || "$server" =~ ^# ]] && continue
    
    echo ""
    echo ">>> Сервер: $server"
    echo "---"
    
    # парсим адрес для поддержки порта (user@host:port)
    if [[ "$server" =~ :([0-9]+)$ ]]; then
        PORT="${BASH_REMATCH[1]}"
        SERVER_HOST="${server%:*}"
        SSH_OPTS="-p $PORT -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
    else
        SERVER_HOST="$server"
        SSH_OPTS="-o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
    fi
    
    # выполняем команду с таймаутом
    if ssh $SSH_OPTS "$SERVER_HOST" "$COMMAND" 2>&1; then
        echo "✓ OK"
    else
        echo "✗ Ошибка подключения"
    fi
    
done < "$SERVERS_FILE"

echo ""
echo "=========================================="
echo "Готово!"

