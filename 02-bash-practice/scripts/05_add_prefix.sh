#!/bin/bash

# добавляет prefix backup_ к файлам

directory=${1:-.}

for file in "$directory"/*; do
    if [ -f "$file" ]; then
        dirname=$(dirname "$file")
        basename=$(basename "$file")
        
        if [[ ! "$basename" =~ ^backup_ ]]; then
            mv "$file" "$dirname/backup_$basename"
            echo "Переименован: $basename -> backup_$basename"
        fi
    fi
done

echo "Готово!"


