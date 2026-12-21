#!/bin/sh
############################################################
#  Save Mode Colors to /home/pi-star/TGIFSpot/ColorThemes.ini                #
#                                                          #
#                                                          #
#                                                          #
#  VE3RD                                        2025-01-16 #
############################################################
set -o errexit

sudo mount -o remount,rw /

#Mode="$1"
Theme="$2"
Split="$3"

sudo sed -i '/^\[/h;G;/MMDVM/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/MMDVM/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini

sudo sed -i '/^\[/h;G;/DMR/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/DMR/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini

sudo sed -i '/^\[/h;G;/YSF/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/YSF/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini

sudo sed -i '/^\[/h;G;/NXDN/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/NXDN/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini

sudo sed -i '/^\[/h;G;/P25/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/P25/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini

sudo sed -i '/^\[/h;G;/D-Star/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/D-Star/s/\(Split=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini


sudo mount -o remount,ro /


