#!/bin/bash
touch "apps.txt"

if [ "$1" = "add" ]; then
    # makes sure user is actually using commands correctly
    if [ $# -ne 4 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh add [\"company\"] [\"role\"] [\"deadline\"]]"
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
        echo "THERE ARE 0 APPLICATIONS IN THE FILE!!!"
    else
        grep -n "" "apps.txt" | sort -t'|' -k3
    fi
elif [ "$1" = "update" ]; then
    # makes sure user is actually using commands correctly
    if [ $# -ne 3 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh update [number] [\"status\"]]"
    else
        # check for proper indices
        if [ $2 -gt $(wc -l < "apps.txt") ]; then
            echo "the application number #$2 DOES NOT EXIST IN THE FILE!!!"
        else
            # saved variable for updated file temporarily so read & right can occur
            saved=$(sed "$2s/[^|]*$/$3/" "apps.txt")
            echo "$saved" > "apps.txt"
            echo "the status of #$2 has been updated to: $3"
            
        fi
    fi

fi

