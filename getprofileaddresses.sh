#!/bin/sh
############################################################
#  Get the Address of Profiles 0..10 from profiles.ini     #
#  Returns a multi string | Separated (11 fields)          #
#                                                          #
#  VE3RD                                     2019-11-17    #
#  rewritten for Pi-Star 4 and 5             2026-12-17    #
############################################################
dirn=/home/pi-star/TGIFSpot/profiles/profiles.ini
key=Address

[ -r "$dirn" ] || { echo "||||||||||"; exit 0; }
awk -v k="$key" '
    { sub(/\r$/, "") }
    /^\[/ { p = -1; h = $0; sub(/[ \t]+$/, "", h)
            if (h ~ /^\[Profile [0-9]+\]$/) { p = h; gsub(/[^0-9]/, "", p); p += 0 }
            next }
    p >= 0 && p <= 10 && !(p in v) {
        i = index($0, "="); if (i == 0) next
        n = substr($0, 1, i - 1); gsub(/^[ \t]+|[ \t]+$/, "", n)
        if (n != k) next
        x = substr($0, i + 1); gsub(/^[ \t]+|[ \t]+$/, "", x); gsub(/"/, "", x)
        v[p] = x
    }
    END { s = v[0]; for (j = 1; j <= 10; j++) s = s "|" v[j]; print s }
' "$dirn"
