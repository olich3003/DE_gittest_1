# Тестирование SSH скриптов

## Настройка тестового сервера

```bash
docker run -p 2222:22 -it --platform linux/x86_64 ubuntu bash

apt update
apt install nano
apt install -y openssh-server
mkdir /var/run/sshd
echo 'root:root' | chpasswd

nano /etc/ssh/sshd_config
# убрать комментарии: Port 22 и PermitRootLogin yes

/usr/sbin/sshd
# выйти из контейнера: Ctrl+P, Ctrl+Q
```

## Тестирование

```bash
cd 03-ssh-practice/scripts

ssh root@localhost -p 2222
# пароль: root

./04_disk_space_monitor.sh root@localhost:2222 80
./06_multi_server_command.sh "uptime" <(echo "root@localhost:2222")
./02_auto_update.sh root@localhost:2222
./01_backup_and_transfer.sh /tmp/test root@localhost:2222 /tmp/backups

docker stop test-ssh-server
docker rm test-ssh-server
```

