#!/bin/sh
####################################################################
#  getuserinfo.sh <callsign or DMR ID> [fields]                    #
#  Looks a caller up in the RadioID list (same CSV columns on both):#
#    Pi-Star 5: /home/nextion-screen/user.csv                      #
#    Pi-Star 4: /usr/local/etc/stripped.csv                        #
#  VE3RD/PHIL and VE3RD-7 are looked up as VE3RD (any case).       #
#  Only the ID or callsign column is matched, exactly.             #
#  Commas/spaces around the argument (,VE3RD,) are ignored.        #
#                                                                  #
#  fields: 1 id  2 call  3 first name  4 last name                 #
#          5 city  6 state  7 country                              #
#          34   = first|last                                       #
#          567  = city|state|country (default)                     #
#          3567 = first|city|state|country                         #
#  Prints "Not Found" if the caller is not in the list.            #
#                                                                  #
#  KF6S/VE3RD                                  2020-11-24          #
####################################################################
[ -z "$1" ] && exit 0
mode=${2:-567}

dirn=""
for f in /home/nextion-screen/user.csv /usr/local/etc/stripped.csv; do
    if [ -r "$f" ]; then dirn=$f; break; fi
done
if [ -z "$dirn" ]; then
    echo "Not Found"
    exit 0
fi

# ",VE3RD," (older screen pages) is accepted too: commas, spaces, CR dropped
key=$(printf '%s' "$1" | tr -d ', \r' | cut -d "/" -f 1 | cut -d "-" -f 1 | tr '[:lower:]' '[:upper:]')
[ -z "$key" ] && { echo "Not Found"; exit 0; }

mt=$(awk -F, -v k="$key" '$1 == k || toupper($2) == k { print; exit }' "$dirn" | tr -d '\r')
if [ -z "$mt" ]; then
    echo "Not Found"
    exit 0
fi

Id=$(echo "$mt" | cut -d ',' -f 1)
Call=$(echo "$mt" | cut -d ',' -f 2)
Name1=$(echo "$mt" | cut -d ',' -f 3)
Name2=$(echo "$mt" | cut -d ',' -f 4)
City=$(echo "$mt" | cut -d ',' -f 5)
State=$(echo "$mt" | cut -d ',' -f 6)
Country=$(echo "$mt" | cut -d ',' -f 7)

case "$mode" in
"1")    echo "$Id" ;;
"2")    echo "$Call" ;;
"3")    echo "$Name1" ;;
"4")    echo "$Name2" ;;
"5")    echo "$City" ;;
"6")    echo "$State" ;;
"7")    echo "$Country" ;;
"34")   echo "$Name1|$Name2" ;;
"567")  echo "$City|$State|$Country" ;;
"3567") echo "$Name1|$City|$State|$Country" ;;
esac
