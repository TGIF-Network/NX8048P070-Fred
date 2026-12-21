#!/bin/sh
############################################################
#  Get Profile from profiles.ini                           #
#  Returns a multi string | Separated                      #
#                                                          #
#  getprofile.sh 0  current settings from MMDVMHost        #
#  getprofile.sh N  Profile N from profiles.ini            #
#  reply: N|Name|RXOffset|TXOffset|RXFreq|TXFreq|Address|WhiteList|Password
#                                                          #
#  Pi-Star 4: /etc/mmdvmhost                               #
#  Pi-Star 5: /etc/mmdvmhost/MMDVM-Host.ini                #
#                                                          #
#  VE3RD                                     2020-05-12    #
#  rewritten for Pi-Star 4 and 5             2026-12-17    #
############################################################
ver="20261217"

dirn=/home/pi-star/TGIFSpot/profiles/profiles.ini
if [ -f /etc/mmdvmhost ]; then
    dirn0=/etc/mmdvmhost                      # Pi-Star 4
else
    dirn0=/etc/mmdvmhost/MMDVM-Host.ini       # Pi-Star 5
fi

[ -z "$1" ] && exit 0

# get FILE SECTION KEY
# The value of KEY in [SECTION] only (stops at the next section).
# Splits on the first "=", trims blanks, drops quotes and CR. Empty if missing.
get()
{
    [ -r "$1" ] || return 0
    awk -v s="[$2]" -v k="$3" '
        { sub(/\r$/, "") }
        /^\[/ { h = $0; sub(/[ \t]+$/, "", h); insec = (h == s); next }
        insec {
            i = index($0, "=")
            if (i == 0) next
            key = substr($0, 1, i - 1)
            gsub(/^[ \t]+|[ \t]+$/, "", key)
            if (key != k) next
            v = substr($0, i + 1)
            gsub(/^[ \t]+|[ \t]+$/, "", v)
            gsub(/"/, "", v)
            print v
            exit
        }' "$1"
}

if [ "$1" = "0" ]; then
    m1=$(get "$dirn0" Modem RXOffset)
    m2=$(get "$dirn0" Modem TXOffset)
    m3=$(get "$dirn0" Info RXFrequency)
    [ -z "$m3" ] && m3=$(get "$dirn0" Modem RXFrequency)            # Pi-Star 5
    m4=$(get "$dirn0" Info TXFrequency)
    [ -z "$m4" ] && m4=$(get "$dirn0" Modem TXFrequency)            # Pi-Star 5
    m5=$(get "$dirn0" "DMR Network" Address)
    [ -z "$m5" ] && m5=$(get "$dirn0" "DMR Network" GatewayAddress) # Pi-Star 5
    m6=$(get "$dirn0" DMR WhiteList)
    m7=$(get "$dirn0" "DMR Network" Password)    # none on Pi-Star 5 (DMRGateway)
    echo "0|Current|$m1|$m2|$m3|$m4|$m5|$m6|$m7"
else
    pnum=$(echo "$1" | sed 's/^0*//'); pnum=${pnum:-0}
    sec="Profile $pnum"
    m0=$(get "$dirn" "$sec" Name)
    m1=$(get "$dirn" "$sec" RXOffset)
    m2=$(get "$dirn" "$sec" TXOffset)
    m3=$(get "$dirn" "$sec" RXFrequency)
    m4=$(get "$dirn" "$sec" TXFrequency)
    m5=$(get "$dirn" "$sec" Address)
    m6=$(get "$dirn" "$sec" WhiteList)
    m7=$(get "$dirn" "$sec" Password)
    echo "$1|$m0|$m1|$m2|$m3|$m4|$m5|$m6|$m7"
fi
