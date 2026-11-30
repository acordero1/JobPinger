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
elif [ "$1" = "due" ]; then
    # makes sure user is actually using commands correctly
    if [ $# -ne 2 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh due [days]]"
    else
        i=1
        while [ $i -le $(wc -l < "apps.txt") ]; do
            # i calculate time until application is due
            line=$(sed -n "${i}p" "apps.txt")
            deadline=$(echo "$line" | awk -F'|' '{print $3}')

            # time differential in seconds because easier that way in bash
            sec_deadline=$(date -j -f "%Y-%m-%d %H:%M" "$deadline 23:59" +%s)
            sec_now=$(date +%s)
            until_due=$((sec_deadline - sec_now))

            days=$((until_due / (60*60*24)))
            hours=$((until_due % (60*60*24) / (60*60)))
            minutes=$((until_due % (60*60) / 60))
            # the actual filter
            if [ $days -le $2 ]; then
                echo "$line (${days}d${hours}h${minutes}m remaining)"
            fi
            i=$((i + 1))
        done

    fi
elif [ "$1" = "notify" ]; then
    # makes sure user is actually using commands correctly
    if [ $# -ne 2 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh notify [days]]"
    else
        # test case: missing subscribed topic
        if [ "$(cat "link.txt")" = "" ]; then
            echo "TOPIC NOT FOUND!!! subscribe to a topic in ntfy app and paste the NAME in link.txt (ntfy.sh/NAME)"
        else
            # test case: nothing to ping for
            if [ "$(./main.sh due $2)" = "" ]; then
                echo "no notif sent, since nothing due  in next $2 days"
            else
                # link nfty subscription to this script
                if curl -s -d "$(./main.sh due $2)" "ntfy.sh/$(cat "link.txt")"; then
                    echo "boom"
                # test case: if sending fails for whatever reason, like wifi outage or something
                else
                    echo "DID NOT SEND!!! error"
                fi
            fi
        fi
    fi

fi

