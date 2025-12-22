#!/bin/bash

# переименовывает файлы в lowercase

directory=${1:-.}

for file in "$directory"/*; do
    if [ -f "$file" ]; then
        dirname=$(dirname "$file")
        basename=$(basename "$file")
        lowercase=$(echo "$basename" | tr '[:upper:]' '[:lower:]')
        
        if [ "$basename" != "$lowercase" ]; then
            mv "$file" "$dirname/$lowercase"
            echo "$basename -> $lowercase"
        fi
    fi
done

echo "Готово!"


