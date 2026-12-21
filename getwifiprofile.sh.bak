#!/bin/sh
############################################################
# Get  WiFi Profile from /home/pi-star/TGIFSpot/profiles/wifiprofiles.ini             #
#  Returns a multi string | Separated                      #
#                                                          #
#                                                          #
#  VE3RD                                     2025-03-14    #
############################################################
set -o errexit
dirn=/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini
if [ -z "$1" ]; then
        exit
        else
pnum=$(echo "$1" | sed 's/^0*//'); pnum=${pnum:-0}   # was declare -i: empty means 0
#pnum="$1"
		m0=$(sed -nr "/^\[Profile$pnum\]/ { :l /^ssid[ ]*=/ { s/.*=[ ]*//; p; q;}; n; b l;}" $dirn)
		m1=$(sed -nr "/^\[Profile$pnum\]/ { :l /^password[ ]*=/ { s/.*=[ ]*//; p; q;}; n; b l;}" $dirn)
		m2=$(sed -nr "/^\[Profile$pnum\]/ { :l /^priority[ ]*=/ { s/.*=[ ]*//; p; q;}; n; b l;}" $dirn)
		m3=$(sed -nr "/^\[Profile$pnum\]/ { :l /^id_str[ ]*=/ { s/.*=[ ]*//; p; q;}; n; b l;}" $dirn)

               	mt="$1|$m0|$m1|$m2|$m3"
		echo "$mt"
fi;

