#!/bin/sh
####################################################################
#  getflag.sh <callsign>                                           #
#  Finds the screen picture (flag) for a callsign, from flags.txt  #
#  next to this script: the longest prefix that matches wins.      #
#  Same file, same paths on Pi-Star 4 and Pi-Star 5.               #
#                                                                  #
#  Prints two values:  flag|user picture                           #
#           59|          VE3RD: Canada flag, no user picture       #
#           216|295      EA7KDO: Spain flag, his own picture       #
#           Not Found    no prefix matches                         #
#  flags.txt lines: prefix flag [user picture]                     #
#  VE3RD/P and VE3RD-7 are looked up as VE3RD (any case).          #
#  Commas/spaces around the argument (,VE3RD,) are ignored.        #
#                                                                  #
#  The table replaces the prefix lookup that each mode page of the #
#  screen used to carry in its own code.                           #
#                                                                  #
#  VE3RD                                       2026-12-21          #
####################################################################
table=/home/pi-star/TGIFSpot/flags.txt
[ -r "$table" ] || table=$(dirname "$0")/flags.txt
if [ ! -r "$table" ]; then
    echo "Not Found"
    exit 0
fi

key=$(printf '%s' "$1" | tr -d ', \r' | cut -d "/" -f 1 | cut -d "-" -f 1 | tr '[:lower:]' '[:upper:]')
[ -z "$key" ] && { echo "Not Found"; exit 0; }

awk -v k="$key" '
    /^#/ || NF < 2 { next }
    { pic[toupper($1)] = $2 "|" $3 }
    END {
        for (n = length(k); n > 0; n--) {
            p = substr(k, 1, n)
            if (p in pic) { print pic[p]; exit }
        }
        print "Not Found"
    }' "$table" | tr -d '\r'
