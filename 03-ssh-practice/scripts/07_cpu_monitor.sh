#!/bin/bash

# мониторинг загрузки CPU на удаленном сервере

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

echo "Мониторинг CPU на $REMOTE..."

# получаем загрузку CPU
CPU_USAGE=$(ssh $SSH_OPTS "$REMOTE_HOST" "top -bn1 | grep 'Cpu(s)' | awk '{print \$2}' | sed 's/%us,//'")

if [ $? -ne 0 ]; then
    echo "Ошибка при подключении к серверу"
    exit 1
fi

# если не удалось получить через top, пробуем через mpstat
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE=$(ssh $SSH_OPTS "$REMOTE_HOST" "mpstat 1 1 | awk '/Average/ {print 100-\$NF}'")
fi

echo "Загрузка CPU: ${CPU_USAGE}%"

# конвертируем в целое число для сравнения
CPU_INT=$(printf "%.0f" "$CPU_USAGE")

if [ "$CPU_INT" -gt "$THRESHOLD" ]; then
    echo "⚠️  ВНИМАНИЕ: Высокая загрузка CPU (больше ${THRESHOLD}%)!"
    
    echo ""
    echo "Топ-10 процессов по CPU:"
    ssh $SSH_OPTS "$REMOTE_HOST" "ps aux --sort=-%cpu | head -11"
    
    echo ""
    read -p "Завершить процессы с высокой нагрузкой? (y/n): " answer
    if [ "$answer" = "y" ]; then
        echo "Введите PID процесса для завершения (или 'q' для выхода):"
        read pid
        if [ "$pid" != "q" ]; then
            ssh $SSH_OPTS "$REMOTE_HOST" "kill -9 $pid"
            echo "Процесс $pid завершен"
        fi
    fi
else
    echo "✓ Загрузка CPU в норме"
fi

echo ""
echo "Общая информация о системе:"
ssh $SSH_OPTS "$REMOTE_HOST" "uptime"

