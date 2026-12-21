#!/bin/sh
############################################################
#  Save Mode Colors Themes to /home/pi-star/TGIFSpot/ColorThemes.ini         #
#                                                          #
#                                                          #
#                                                          #
#  VE3RD                                        2025-01-17 #
############################################################
set -o errexit

sudo mount -o remount,rw /

sudo sed -i '/^\[/h;G;/MMDVM/s/\(Theme=\).*/\1'"$1"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/DMR/s/\(Theme=\).*/\1'"$2"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/YSF/s/\(Theme=\).*/\1'"$3"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/NXDN/s/\(Theme=\).*/\1'"$4"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/P25/s/\(Theme=\).*/\1'"$5"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/D-Star/s/\(Theme=\).*/\1'"$6"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini
sudo sed -i '/^\[/h;G;/M17/s/\(Theme=\).*/\1'"$7"'/m;P;d'  /home/pi-star/TGIFSpot/ColorThemes.ini


sudo mount -o remount,ro /


