#!/bin/bash

# создает архив с текущей датой

directory=${1:-.}
date_str=$(date +%Y%m%d_%H%M%S)
archive_name="backup_$date_str.tar.gz"

tar -czf "$archive_name" "$directory"

echo "Создан архив: $archive_name"


