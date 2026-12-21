
############################################################
#  Set WiFi Profile List                                   #
#  VE3RD                                      2026-12-13   #
############################################################
set -o errexit
sudo mount -o remount,rw /
#echo "Save to Profile"
dirn=/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini
if [ -z "$3" ]; then
   exit
fi


        sudo sed -i '/^\[/h;G;/Profile0/s/\(id_str=\).*/\1'"$1"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile1/s/\(id_str=\).*/\1'"$2"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile2/s/\(id_str=\).*/\1'"$3"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile3/s/\(id_str=\).*/\1'"$4"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile4/s/\(id_str=\).*/\1'"$5"'/m;P;d' $dirn

        sudo sed -i '/^\[/h;G;/Profile0/s/\(priority=\).*/\1'"$1"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile1/s/\(priority=\).*/\1'"$2"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile2/s/\(priority=\).*/\1'"$3"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile3/s/\(priority=\).*/\1'"$4"'/m;P;d' $dirn
        sudo sed -i '/^\[/h;G;/Profile4/s/\(priority=\).*/\1'"$5"'/m;P;d' $dirn







#!/bin/sh
############################################################
#  Set WiFi Profile List                                   #
#  Screen sends ONE argument, | separated:                 #
#    id0|id1|id2|id3|id4|pr0|pr1|pr2|pr3|pr4               #
#  (t500-t504 = id_str, t400-t404 = priority)              #
#  Profile number = position in the list (0 to 4)          #
#  VE3RD                                      2026-12-13   #
############################################################
set -o errexit
dirn=/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini

# "$*" so it still works if the screen's text arrives split into several args
IFS='|' read -r N0 N1 N2 N3 N4 P0 P1 P2 P3 P4 <<EOF
$*
EOF

# All 10 fields must be there (old script exited when $3 was missing)
if [ -z "$P4" ]; then
   exit 0
fi
export N0 N1 N2 N3 N4 P0 P1 P2 P3 P4

# Values go in through ENVIRON, so / & \ in an id_str cannot break the edit
tmp="$dirn.tmp"
awk '
/^\[/ { p = $0; sub(/^\[Profile/, "", p); sub(/\].*$/, "", p); if (p !~ /^[0-4]$/) p = "" }
p != "" && /^id_str[ ]*=/   { print "id_str=" ENVIRON["N" p]; next }
p != "" && /^priority[ ]*=/ { print "priority=" ENVIRON["P" p]; next }
{ print }
' "$dirn" > "$tmp"
cat "$tmp" > "$dirn"
rm -f "$tmp"

