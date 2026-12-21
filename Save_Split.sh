#! /bin/bash
#############################################
# Save Split Button Red/Green Status        #
#                                           #
#                                           #
#                                           #
#                                           #
#                                           #
# EA7KDO                          11/4/2020 #
#############################################
set -o errexit

if [ "$1" = 0 ]; then
sudo rm -f /home/pi-star/TGIFSpot/Split.txt
sudo echo "Red" >> /home/pi-star/TGIFSpot/Split.txt
fi

if [ "$1" = 1 ]; then
sudo rm -f /home/pi-star/TGIFSpot/Split.txt
sudo echo "Green" >> /home/pi-star/TGIFSpot/Split.txt
fi

