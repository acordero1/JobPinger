#!/bin/bash
cmd=0

# [LOGIC] != instead of -ne so typing letters does not result in a crash
while [ "$cmd" != "6" ]; do
    echo " "
    # [LOGIC] design choices that look pretty
    echo "=================================================="
    # [LOGIC] pulls via cat because before the ascii text was really weird in terms of the backslashes and special characters when it was here in a quote block.
    cat "logo.txt"
    echo " "
    echo "=================================================="
    echo " "
    echo "1 ) add an application"
    echo "2 ) list applications"
    echo "3 ) update application status"
    echo "4 ) show upcoming deadlines"
    echo "5 ) push notification to phone"
    echo "6 ) exit"

    # [LOGIC] every command here calls its respective command from main.sh which is super useful for keeping the two files/ways of calling commands in sync
    read -p "choose a number: " cmd
    if [ "$cmd" = "1" ]; then
        read -p "org: " org
        read -p "position: " position
        read -p "deadline (YYYY-MM-DD): " deadline
        ./main.sh add "$org" "$position" "$deadline"
    elif [ "$cmd" = "2" ]; then
        ./main.sh list
    elif [ "$cmd" = "3" ]; then
        # [LOGIC] shows the list first so the user remembers what they input
        ./main.sh list
        read -p "application #: " num
        read -p "new status: " status
        ./main.sh update "$num" "$status"
    elif [ "$cmd" = "4" ]; then
        read -p "show all entries within x days: " days
        ./main.sh due "$days"
    elif [ "$cmd" = "5" ]; then
        read -p "push for all entries within x days: " days
        ./main.sh notify "$days"
    elif [ "$cmd" = "6" ]; then
        echo "bye bye :)"
    else
        echo "TRY AGAIN!!! (pick from num 1-6)"
    fi

done