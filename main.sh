#!/bin/bash

# [FORMAT] the format uses | (like organization/company|position|deadline|status) to account for potential spaces in the names

# [CHECK] creates the file on the first run so that all commands below assume its existence
touch "apps.txt"

if [ "$1" = "add" ]; then
    # [CHECK] ensures exactly four arguments; anything else is an error and might mean something like an entry with multiple words was not put in quotes. Many of the subsequent commands have analogous logic
    if [ $# -ne 4 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh add [\"company\"] [\"role\"] [\"deadline\"]]"
    else
        # [CHECK] rejects non-optimal formatted dates. it is useful for mathematical operations to be performed later with ease.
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
        # [LOGIC] numbers the lines before sorting so numbers accurately reflect the correct entry in the apps file. also sorts by deadline, because that is the ideal order for someone applying to internships to see.
        grep -n "" "apps.txt" | sort -t'|' -k3
    fi
elif [ "$1" = "update" ]; then
    if [ $# -ne 3 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh update [number] [\"status\"]]"
    else
        # [CHECK] ensures numbers remain smaller than the number of lines (or at most the number of lines), because if not, then entries that don't exist would undergo attempted access/retrieval
        if [ $2 -gt $(wc -l < "apps.txt") ]; then
            echo "the application number #$2 DOES NOT EXIST IN THE FILE!!!"
        else
            # [LOGIC] everything after the last | is recognized as the status, making JobPinger compatible with multi-word statuses. The output from sed is saved to a var because otherwise its contents would be emptied and forgotten
            saved=$(sed "$2s/[^|]*$/$3/" "apps.txt")
            echo "$saved" > "apps.txt"
            echo "the status of #$2 has been updated to: $3"
            
        fi
    fi
elif [ "$1" = "due" ]; then
    if [ $# -ne 2 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh due [days]]"
    else
        i=1
        while [ $i -le $(wc -l < "apps.txt") ]; do
            line=$(sed -n "${i}p" "apps.txt")
            deadline=$(echo "$line" | awk -F'|' '{print $3}')

            # [LOGIC] apparently bash is incapable of subtracting dates natively, so conversion into seconds allows us to perform mathematical operations on them. 11:59pm is the assumed deadline time. the usage of -j -f is unique to macOS which is why JobPinger requires macOS.
            sec_deadline=$(date -j -f "%Y-%m-%d %H:%M" "$deadline 23:59" +%s)
            sec_now=$(date +%s)
            until_due=$((sec_deadline - sec_now))

            days=$((until_due / (60*60*24)))
            hours=$((until_due % (60*60*24) / (60*60)))
            minutes=$((until_due % (60*60) / 60))
            # [LOGIC] notice there is no check for passed dates. this is intentional functionality because some job applications may remain open after their due date, and users may be able to squeeze in last-minute submissions
            if [ $days -le $2 ]; then
                echo "$line (${days}d${hours}h${minutes}m remaining)"
            fi
            i=$((i + 1))
        done

    fi
elif [ "$1" = "notify" ]; then
    if [ $# -ne 2 ]; then
        echo "INCORRECT USAGE!!! should be [./main.sh notify [days]]"
    else
        # [LOGIC] ntfy uses "topics" which are basically channels that messages get sent to (so in this way this app is kind of similar to how Discord webhooks would send pings in channels back in the day). By putting it in a txt, the topic name is not hardcoded and user can init it
        if [ "$(cat "link.txt")" = "" ]; then
            echo "TOPIC NOT FOUND!!! subscribe to a topic in ntfy app and paste the NAME in link.txt (ntfy.sh/NAME)"
        else
            # [LOGIC] calls due command to run datetime math operations again, so the math only exists in one place
            if [ "$(./main.sh due $2)" = "" ]; then
                echo "no notif sent, since nothing due in next $2 days"
            else
                # [CHECK] checking the curl itself is an error check in the case of things like one's network falling off. also hides curl's output in terminal because it is not visually appealing (e.g. ugly)
                if curl -s -o /dev/null -d "$(./main.sh due $2)" "ntfy.sh/$(cat "link.txt")"; then
                    echo "boom"
                # test case: if sending fails for whatever reason, like wifi outage or something
                else
                    echo "DID NOT SEND!!! error"
                fi
            fi
        fi
    fi

fi

