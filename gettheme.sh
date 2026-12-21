#!/bin/sh
############################################################
#  gettheme.sh <number>                                    #
#  One colour set by number, for the Colors2 page, read    #
#  from /home/pi-star/TGIFSpot/ColorThemes.ini             #
#                                                          #
#  <number>  0-9 (the [Theme<number>] section)             #
#  Prints    N||Color|CB1|CT1|CB2|CT2                      #
#            e.g. 4||Blue|2047|14|14|2047                  #
#            ||NA|||| if the number or file is unknown     #
#  Same layout as getcolorset.sh. Split is empty: a colour #
#  set has no split, a mode page does. Field 2 is the      #
#  set's Color= name, for information: the screen reads    #
#  fields 0 and 3-6 only.                                  #
#                                                          #
#  VE3RD                                      2026-12-05   #
############################################################
INI=/home/pi-star/TGIFSpot/ColorThemes.ini
EMPTY="||NA||||"

case "$1" in
    [0-9]) NUM="$1" ;;
    *) echo "$EMPTY"; exit 0 ;;
esac

if [ ! -r "$INI" ]; then
    echo "$EMPTY"
    exit 0
fi

# getval <section> <key>: the value of <key> in [<section>], empty if missing.
# Exact names, spaces around "=" allowed, Windows line endings ignored.
getval() {
    awk -v sec="[$1]" -v want="$2" '
        { sub(/\r$/, "") }
        /^[ \t]*\[/ {
            name = $0
            gsub(/^[ \t]+|[ \t]+$/, "", name)
            insec = (name == sec)
            next
        }
        insec {
            i = index($0, "=")
            if (i == 0) next
            key = substr($0, 1, i - 1)
            gsub(/^[ \t]+|[ \t]+$/, "", key)
            if (key == want) {
                val = substr($0, i + 1)
                gsub(/^[ \t]+|[ \t]+$/, "", val)
                print val
                exit
            }
        }' "$INI"
}

# the name, without anything that would break the screen's "|" fields or quotes
NAME=$(getval "Theme$NUM" Color | tr -d '|"\\')
[ -n "$NAME" ] || NAME="NA"

CB1=$(getval "Theme$NUM" CB1)
CT1=$(getval "Theme$NUM" CT1)
CB2=$(getval "Theme$NUM" CB2)
CT2=$(getval "Theme$NUM" CT2)

echo "$NUM||$NAME|$CB1|$CT1|$CB2|$CT2"
