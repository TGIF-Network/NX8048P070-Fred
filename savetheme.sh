#!/bin/sh
############################################################
#  Save Color Theme                                        #
#  Support code 0-9                                        #
#                                                          #
#                                                          #
#                                                          #
#  KF6S                                         05-07-2020 #
############################################################
set -o errexit

#!/bin/bash
############################################################
#   Set one mode Colors on Colors.ini                      #
#  						           #
#  						           #
#  VE3RD                                        2024-12-24 #
############################################################
set -o errexit
sudo mount -o remount,rw /

Mode="$1"
Theme="$2"
Split="$3"
Color="$4"

#sn=$(sed -nr "/^\['"Mode"']/ { :1 /^Set[ ]*=/ { s/.*=[ ]*//; p; q;}; n; b 1;}" /home/pi-star/TGIFSpot/Colors.ini)

sudo sed -i '/^\[/h;G;/'"$Mode"'/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/'"$Mode"'/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/'"$Mode"'/s/\(Color=\).*/\1'"$4"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini


sudo mount -o remount,ro /

exit





if [ "$1" = 0 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Original" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 1 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Black" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 2 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Green" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 3 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Yellow" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 4 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Blue" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 5 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Red" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 6 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Custom6" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 7 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Custom7" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 8 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Custom8" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi

if [ "$1" = 9 ]; then
sudo rm -f /home/pi-star/TGIFSpot/ColorTheme.txt
sudo echo "Custom9" >> /home/pi-star/TGIFSpot/ColorTheme.txt
fi
