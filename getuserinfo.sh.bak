#!/bin/sh
####################################################################
#  Get Name From:                                                  #
#  /home/pi-star/TGIFSpot/stripped.csv using call sign or dgid     #
#   as key                                                         #
#  Pass call sign or dgid in $1                                    #
#  Pass Field Number in $2                                         #
#                                                                  #
#                                                                  #
#  KF6S/VE3RD                                  2020-11-24          #
####################################################################
set -o errexit

if [ -z "$1" ]; then
         exit
fi
mode="567"
if [ -z "$2" ]; then
  mode="567"
else
  mode="$2"       
fi

dirn=/home/nextion-screen/user.csv
call1="$1"

call=$(echo "$call1" | cut -d "/" -f 1 | cut -d "-" -f1 )
#echo "Call = $call"

mt=$(sudo sed -n '/'"$call"'/p' $dirn | head -n 1)
if [ -z "$mt" ]; then
   echo "Not Found"
   exit
fi

#echo $mt

Id=$(echo "$mt" | cut -d ',' -f 1)
Call=$(echo "$mt" | cut -d ',' -f 2)
Name1=$(echo "$mt" | cut -d ',' -f 3)
Name2=$(echo "$mt" | cut -d ',' -f 4)
City=$(echo "$mt" | cut -d ',' -f 5)
State=$(echo "$mt" | cut -d ',' -f 6)
Country=$(echo "$mt" | cut -d ',' -f 7)

case "$mode" in
"1")
echo "$Id"
;;
"2")
echo "$Call"
;;
"3")
echo "$Name1"
;;
"4")
echo "$Name2"
;;
"5")
echo "$City"
;;
"6")
echo "$State"
;;
"7")
echo "$Country"
;;
"34")
echo "$Name1|$Name2"
;;
"567")
echo "$City|$State|$Country"
;;
"3567")
echo "$Name1|$City|$State|$Country"
;;
esac

