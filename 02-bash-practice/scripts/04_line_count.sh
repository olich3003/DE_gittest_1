#!/bin/bash

# считает количество строк в файле

if [ $# -eq 0 ]; then
    echo "Использование: $0 <имя_файла>"
    exit 1
fi

filename=$1

if [ ! -f "$filename" ]; then
    echo "Ошибка: файл $filename не найден"
    exit 1
fi

lines=$(wc -l < "$filename")
echo "В файле $filename найдено $lines строк"


