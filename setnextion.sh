#!/bin/sh
############################################################
#  Set System Paraams                                      #
#  VE3RD                                      2025-02-10   #
############################################################
set -o errexit


set -o errexit
ver="20250210"
dirn=/home/pi-star/TGIFSpot/profiles/profiles.ini
if [ -z "$6" ]; then
        exit
fi
# arguments as a0 a1 a2 ... (was a bash array)
i=0; for a in "$@"; do eval "a$i=\$a"; i=$((i+1)); done
p0=${a0}
p1=${a1}
p2=${a2}
p3=${a3}
p4=${a4}
p5=${a5}
echo "$p0 $p1 $p2 $p3 $p4 $p5" 
sudo mount -o remount,rw /
                sudo sed -i '/^\[/h;G;/Nextion/s/\(^Brightness=\).*/\1'"$p4"'/m;P;d' /etc/mmdvmhost
                sudo sed -i '/^\[/h;G;/Nextion/s/\(^IdleBrightness=\).*/\1'"$p5"'/m;P;d' /etc/mmdvmhost


                sudo sed -i '/^\[/h;G;/NextionDriver/s/\(^LogLevel=\).*/\1'"$p0"'/m;P;d' /etc/mmdvmhost
                sudo sed -i '/^\[/h;G;/NextionDriver/s/\(^WaitForLan=\).*/\1'"$p1"'/m;P;d' /etc/mmdvmhost
                sudo sed -i '/^\[/h;G;/NextionDriver/s/\(^SleepWhenInactive=\).*/\1'"$p2"'/m;P;d' /etc/mmdvmhost
                sudo sed -i '/^\[/h;G;/NextionDriver/s/\(^RemoveDim=\).*/\1'"$p3"'/m;P;d' /etc/mmdvmhost

