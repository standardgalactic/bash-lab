#!/usr/bin/env bash
# Lab 05: FizzBuzz Without FizzBuzz
# Teaches: Loops, arithmetic, modulo, conditionals

if (( $# == 0 )); then
    echo "Usage: $0 MAX_NUMBER" >&2
    exit 1
fi

max=$1

for (( i = 1; i <= max; i++ )); do
    output=""
    
    # Divisible by 3
    if (( i % 3 == 0 )); then
        output+="Fizz"
    fi
    
    # Divisible by 5
    if (( i % 5 == 0 )); then
        output+="Buzz"
    fi
    
    # If no divisibility, print number
    if [[ -z "$output" ]]; then
        output=$i
    fi
    
    echo "$output"
done
