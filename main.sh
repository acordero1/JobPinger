#!/bin/bash
touch "apps.txt"

if [ "$1" = "add" ]; then
    # makes sure user is actually using commands correctly
    if [ $# -ne 4 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh add [\"company\"] [\"role\"] [\"deadline\"]"
    else
        # datetime check
        if ! echo "$4" | grep -q "^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$"; then
            echo "INCORRECT INPUT OF DATETIME!!! use YYYY-MM-DD"
        else
            echo "$2|$3|$4|researched" >> "apps.txt"
            echo "$3 @ $2 (due $4)"
        fi
    fi
elif [ "$1" = "list" ]; then
    if [ $(wc -l < "apps.txt" ) -eq 0 ]; then
        echo "there are 0 applications in the file"
    else
        grep -n "" "apps.txt" | sort -t'|' -k3
    fi
fi

