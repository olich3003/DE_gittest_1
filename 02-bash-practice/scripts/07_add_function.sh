#!/bin/bash

# функция сложения двух чисел

add_numbers() {
    local num1=$1
    local num2=$2
    local sum=$((num1 + num2))
    echo $sum
}

echo "Введи первое число:"
read a

echo "Введи второе число:"
read b

result=$(add_numbers $a $b)
echo "Сумма: $result"


