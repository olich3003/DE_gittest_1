#!/bin/bash

# проверяет использование диска

threshold=80

usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

echo "Использование диска: $usage%"

if [ $usage -gt $threshold ]; then
    echo "ВНИМАНИЕ: Диск заполнен больше чем на $threshold%!"
else
    echo "Место на диске в норме"
fi


