#!/bin/bash

# Скрипт для создания тестового SSH сервера через Docker
# По инструкции из вебинара 10

echo "Создание тестового SSH сервера в Docker..."

# Останавливаем и удаляем старый контейнер если есть
docker stop test-ssh-server 2>/dev/null
docker rm test-ssh-server 2>/dev/null

# Запускаем контейнер Ubuntu
echo "Запуск контейнера..."
docker run -d --name test-ssh-server -p 2222:22 --platform linux/x86_64 ubuntu bash -c "
    apt update && \
    apt install -y openssh-server nano && \
    mkdir -p /var/run/sshd && \
    echo 'root:root' | chpasswd && \
    sed -i 's/#Port 22/Port 22/' /etc/ssh/sshd_config && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    /usr/sbin/sshd -D
"

# Ждем пока контейнер запустится
echo "Ожидание запуска SSH сервера..."
sleep 5

# Проверяем что контейнер работает
if docker ps | grep -q test-ssh-server; then
    echo "✓ SSH сервер запущен!"
    echo ""
    echo "Подключение:"
    echo "  ssh root@localhost -p 2222"
    echo "  Пароль: root"
    echo ""
    echo "Для тестирования скриптов используйте:"
    echo "  root@localhost:2222"
    echo ""
    echo "Остановить сервер:"
    echo "  docker stop test-ssh-server"
    echo "  docker rm test-ssh-server"
else
    echo "✗ Ошибка при запуске контейнера"
    docker logs test-ssh-server
fi

