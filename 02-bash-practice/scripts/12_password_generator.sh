#!/bin/bash

# генерирует случайный пароль

length=${1:-12}

password=$(LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c $length)

echo "Сгенерированный пароль: $password"

