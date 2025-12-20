#!/bin/bash

# генерирует случайный пароль

length=${1:-12}

password=$(tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c $length)

echo "Сгенерированный пароль: $password"

