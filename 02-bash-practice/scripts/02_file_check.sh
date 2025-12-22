#!/bin/bash

# проверяет существует ли файл

echo "Введи имя файла для проверки:"
read filename

if [ -f "$filename" ]; then
    echo "Файл $filename существует"
else
    echo "Файл $filename не найден"
fi


