#!/bin/sh
########################################
#  Save DIM value for Info page slider #
#                                      #
#  KF6S                     11-23-2020 #
########################################
set -o errexit

# Use passed DIM value in $1 if present or default to 90 if not passed

if [ -z "$1" ]; then
         DIM="90"
         else DIM=$1
fi

sudo rm -f /home/pi-star/TGIFSpot/DIM.txt
sudo echo $DIM >> /home/pi-star/TGIFSpot/DIM.txt
