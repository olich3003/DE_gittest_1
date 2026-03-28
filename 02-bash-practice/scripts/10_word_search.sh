#!/bin/bash

# ищет слово в файле

if [ $# -lt 2 ]; then
    echo "Использование: $0 <файл> <слово>"
    exit 1
fi

filename=$1
word=$2

if [ ! -f "$filename" ]; then
    echo "Файл $filename не найден"
    exit 1
fi

echo "Поиск слова '$word' в файле $filename:"
grep -n "$word" "$filename"

if [ $? -eq 0 ]; then
    echo "Слово найдено!"
else
    echo "Слово не найдено"
fi


