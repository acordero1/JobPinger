#!/bin/bash
cmd=0

while [ "$cmd" != "6" ]; do
    # terminal tool formatting
    echo " "
    echo "=================================================="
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

    # calls main.sh commands for ease of use of user
    read -p "choose a number: " cmd
    if [ "$cmd" = "1" ]; then
        read -p "org: " org
        read -p "position: " position
        read -p "deadline: " deadline
        ./main.sh add "$org" "$position" "$deadline"
    elif [ "$cmd" = "2" ]; then
        ./main.sh list
    elif [ "$cmd" = "3" ]; then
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