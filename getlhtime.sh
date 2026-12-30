#!/bin/sh
#################################################
#  Get Last Heard Liost from MMDVMHost Log	#
#						#
#						#
#  VE3RD 			2020-05-03	#
#  2026-12-30: read only. No remount rw, no	#
#  lh2_start.txt / lhlog.txt (nothing reads	#
#  them), so the card is no longer left rw.	#
#################################################
set -o errexit

name=""
pl=""

######################################
#Start of Main Program
######################################

f1=$(ls -tr /var/log/pi-star/MMDVM* | tail -1)
list1=$(sudo sed -n '/from/p' $f1 | tail -1)

mode=$(echo "$list1" | cut -d " " -f4 | sed 's/,//g' )
dt=$(echo "$list1" | cut -d " " -f2 )
dur=$(echo "$list1" | cut -d " " -f18 )
tm1=$(echo "$list1" | cut -d " " -f3 | cut -d "." -f1)
tm=$(date -d "${tm1%?} UTC" '+%R')
tm="$tm""/""$dur"
echo "$tm|$mode"
