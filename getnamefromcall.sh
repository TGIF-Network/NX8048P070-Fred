#!/bin/sh
############################################################
#  Get Name From:                                          #
#  the ID database using call sign as key #
#  Pass call sign in $1                                    #
#                                                          #
#                                                          #
#                                                          #
#  KF6S                                        11-20-2020  #
############################################################
# ID database (same columns on both): Pi-Star 5 /home/nextion-screen/user.csv, Pi-Star 4 /usr/local/etc/stripped.csv   2026-12-20
IDDB=/usr/local/etc/stripped.csv
[ -r /home/nextion-screen/user.csv ] && IDDB=/home/nextion-screen/user.csv
set -o errexit

if [ -z "$1" ]; then
         exit
fi


NAME=$(cat "$IDDB" | grep -w -F $1 | head -1 | awk -F, '{print $3}')

if [ -z "$NAME" ]; then
    echo "Not Found"
        else
    echo $NAME
fi
