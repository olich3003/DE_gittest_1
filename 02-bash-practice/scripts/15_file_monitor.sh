#!/bin/bash

# следит за изменениями файла

if [ $# -eq 0 ]; then
    echo "Использование: $0 <файл>"
    exit 1
fi

file=$1

if [ ! -f "$file" ]; then
    echo "Файл $file не найден"
    exit 1
fi

echo "Мониторинг файла $file (Ctrl+C для выхода)..."

last_modified=$(stat -f %m "$file" 2>/dev/null || stat -c %Y "$file")

while true; do
    current_modified=$(stat -f %m "$file" 2>/dev/null || stat -c %Y "$file")
    
    if [ "$current_modified" != "$last_modified" ]; then
        echo "$(date): Файл $file изменен!"
        last_modified=$current_modified
    fi
    
    sleep 2
done


