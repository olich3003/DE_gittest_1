#!/bin/bash

# сравнивает два числа

echo "Введи первое число:"
read num1

echo "Введи второе число:"
read num2

if [ $num1 -gt $num2 ]; then
    echo "$num1 больше $num2"
elif [ $num1 -lt $num2 ]; then
    echo "$num1 меньше $num2"
else
    echo "$num1 равно $num2"
fi


