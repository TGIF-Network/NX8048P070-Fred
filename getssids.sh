#!/bin/sh
###############################################################
# Support for Nextion Screen to format ESSID list for screen  #
#                                                             #
#                                                             #
#                                                             #
#                                                             #
# KF6S                                            07-01-2019  #
###############################################################




sudo mount -o remount,rw /
sleep 1s
sudo iwlist wlan0 scan | grep ESSID | awk '{print $1}' > /home/pi-star/TGIFSpot/essid.txt
##sudo rm /home/pi-star/TGIFSpot/essid.txt
input="/home/pi-star/TGIFSpot/essid.txt"
sudo rm /home/pi-star/TGIFSpot/essid2.txt
output="/home/pi-star/TGIFSpot/essid2.txt"
index=1
while IFS= read -r line
do
  echo "#"$index "$line" "  " >> $output
  index=$((index+1))
done < "$input"
cat /home/pi-star/TGIFSpot/essid2.txt | tr -d '\n' > /home/pi-star/TGIFSpot/essid3.txt
cat /home/pi-star/TGIFSpot/essid3.txt | awk '{ gsub ( "\"", "", $0); print substr( $0, 0, 80 ) }'
