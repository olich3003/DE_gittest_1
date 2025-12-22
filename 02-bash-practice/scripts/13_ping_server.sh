#!/bin/bash

# проверяет доступность сервера

if [ $# -eq 0 ]; then
    echo "Использование: $0 <адрес_сервера>"
    exit 1
fi

server=$1

echo "Проверка доступности $server..."

if ping -c 3 $server > /dev/null 2>&1; then
    echo "Сервер $server доступен"
else
    echo "Сервер $server недоступен"
fi


