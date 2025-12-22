#!/bin/bash

# удаляет файлы старше 7 дней

directory=${1:-.}

if [ ! -d "$directory" ]; then
    echo "Директория $directory не найдена"
    exit 1
fi

echo "Удаление файлов старше 7 дней из $directory..."

find "$directory" -type f -mtime +7 -print -delete

echo "Готово!"


