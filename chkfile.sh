#!/bin/sh
#########################################################
#  Check if a file exists                               #
#                                                       #
#  KF6S 06-04-2020                                      #
#########################################################
set -o errexit
#
#echo $1
FILE="/home/pi-star/TGIFSpot/$1"
#echo $FILE

if [ -f "$FILE" ]; then
   echo "TRUE"
else
   echo "FALSE"
fi;


