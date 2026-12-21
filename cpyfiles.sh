#!/bin/sh
#############################################################
#  Nextion Support for Nextion screen. Used to copy         #
#  files from correct screen model repository to the        #
#  /home/pi-star/TGIFSpot directory.                        #
#                                                           #
#  The .ini files hold the user's settings, so an existing  #
#  one is never overwritten. A missing one is taken from    #
#  /etc (the old location), else from the package.          #
#                                                           #
#  KF6S                                         03-10-2020  #
#  VE3RD  one folder for Pi-Star 4 and the Beta  2026-12-06 #
#  VE3RD  (wifi)profiles.ini -> TGIFSpot/profiles 2026-12-08#
#  VE3RD  profiles2.ini -> TGIFSpot/profiles      2026-12-12#
#############################################################
SRC=/home/pi-star/Nextion_Temp
DST=/home/pi-star/TGIFSpot

sudo mount -o remount,rw /
sudo mkdir -p "$DST"
sudo cp "$SRC"/*.sh "$DST"
sudo cp "$SRC"/*.fw "$DST" 2>/dev/null
sudo chmod +x "$DST"/*.sh

#  profiles.ini, profiles2.ini, wifiprofiles.ini, wpa_supplicant.conf hold passwords: they live
#  in $DST/profiles, which is never published
sudo mkdir -p "$DST/profiles"
for ini in ColorThemes.ini profiles.ini profiles2.ini wifiprofiles.ini wpa_supplicant.conf; do
    to="$DST/$ini"
    [ "$ini" != ColorThemes.ini ] && to="$DST/profiles/$ini"
    if [ ! -f "$to" ]; then
        if [ "$to" != "$DST/$ini" ] && [ -f "$DST/$ini" ]; then
            sudo mv "$DST/$ini" "$to"
        elif [ -f "/etc/$ini" ]; then
            sudo cp "/etc/$ini" "$to"
        elif [ -f "$SRC/$ini" ]; then
            sudo cp "$SRC/$ini" "$to"
        fi
    fi
    [ "$to" != "$DST/$ini" ] && [ -f "$to" ] && sudo rm -f "$DST/$ini"
done
