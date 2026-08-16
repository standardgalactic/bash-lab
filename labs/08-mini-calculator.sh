#!/usr/bin/env bash
# Lab 08: Mini Calculator
# Teaches: Functions, argument routing, decomposition

add() {
    echo $(( $1 + $2 ))
}

subtract() {
    echo $(( $1 - $2 ))
}

multiply() {
    echo $(( $1 * $2 ))
}

divide() {
    if (( $2 == 0 )); then
        echo "Error: Division by zero" >&2
        return 1
    fi
    echo $(( $1 / $2 ))
}

# Main dispatcher
if (( $# < 3 )); then
    echo "Usage: $0 OPERATION NUM1 NUM2" >&2
    echo "Operations: add, subtract, multiply, divide" >&2
    exit 1
fi

operation=$1
num1=$2
num2=$3

case "$operation" in
    add)
        add "$num1" "$num2"
        ;;
    subtract)
        subtract "$num1" "$num2"
        ;;
    multiply)
        multiply "$num1" "$num2"
        ;;
    divide)
        divide "$num1" "$num2"
        ;;
    *)
        echo "Unknown operation: $operation" >&2
        exit 1
        ;;
esac
