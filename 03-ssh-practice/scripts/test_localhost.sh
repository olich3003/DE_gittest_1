#!/bin/bash
# Тест SSH скриптов на localhost

# Создаем тестовую папку
mkdir -p /tmp/test_backup
echo "test file" > /tmp/test_backup/test.txt

# Тест 1: backup and transfer (на localhost)
echo "=== Тест 1: Backup and Transfer ==="
./01_backup_and_transfer.sh /tmp/test_backup $USER@localhost /tmp/backups 2>&1 | head -5

# Тест 4: disk space monitor (на localhost)
echo ""
echo "=== Тест 4: Disk Space Monitor ==="
./04_disk_space_monitor.sh $USER@localhost 80 2>&1 | head -10

# Очистка
rm -rf /tmp/test_backup /tmp/backups
