#!/bin/sh
############################################################
#  getcolorset.sh - colours from                           #
#  /home/pi-star/TGIFSpot/ColorThemes.ini                  #
#                                                          #
#  Takes the same arguments the screen already sends:      #
#                                                          #
#  getcolorset.sh 0 <page>   mode page (first arg ignored) #
#     <page> MMDVM DMR YSF NXDN P25 D-Star M17             #
#     Prints Theme|Split|Page|CB1|CT1|CB2|CT2              #
#     e.g.   4|1|MMDVM|2047|14|14|2047                     #
#                                                          #
#  getcolorset.sh <0-9>      Colors2 page, one colour set  #
#     Prints N||Color|CB1|CT1|CB2|CT2                      #
#     e.g.   4||Blue|2047|14|14|2047                       #
#                                                          #
#  Errors: ||<page>|||| if the file or theme is missing,   #
#          ||NA|||| if the arguments are not understood.   #
#  Field 2 is for information: the screen skips it.        #
#                                                          #
#  VE3RD                                      2026-12-05   #
############################################################
INI=/home/pi-star/TGIFSpot/ColorThemes.ini
EMPTY="||NA||||"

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

# colours <N>: CB1|CT1|CB2|CT2 of [Theme<N>]
colours() {
    echo "$(getval "Theme$1" CB1)|$(getval "Theme$1" CT1)|$(getval "Theme$1" CB2)|$(getval "Theme$1" CT2)"
}

# Two arguments: mode page. The first one (the old slot/theme number) is ignored.
if [ $# -ge 2 ]; then
    case "$2" in
        MMDVM|DMR|YSF|NXDN|P25|D-Star|M17) PAGE="$2" ;;
        *) echo "$EMPTY"; exit 0 ;;
    esac
    EMPTY="||$PAGE||||"
    [ -r "$INI" ] || { echo "$EMPTY"; exit 0; }

    THEME=$(getval "$PAGE" Theme)
    SPLIT=$(getval "$PAGE" Split)
    case "$THEME" in
        ''|*[!0-9]*) echo "$EMPTY"; exit 0 ;;    # no number, no [Theme<N>] to read
    esac
    echo "$THEME|$SPLIT|$PAGE|$(colours "$THEME")"
    exit 0
fi

# One argument: a colour set number, for the Colors2 page.
case "$1" in
    [0-9]) NUM="$1" ;;
    *) echo "$EMPTY"; exit 0 ;;
esac
[ -r "$INI" ] || { echo "$EMPTY"; exit 0; }

# the name, without anything that would break the screen's "|" fields or quotes
NAME=$(getval "Theme$NUM" Color | tr -d '|"\\')
[ -n "$NAME" ] || NAME="NA"
echo "$NUM||$NAME|$(colours "$NUM")"
