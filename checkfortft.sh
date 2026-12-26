#!/bin/sh
############################################################
#  checkfortft.sh: is there a TFT ready to flash?          #
#  VE3RD                                     2019-11-17    #
#  VE3RD  2026-12-22: same answer on Pi-Star 4 and 5       #
#   - the answer gives the TFT's date (send-tft shows)    #
#   - the TFT is looked for where the screen is flashed    #
#     from: Pi-Star 4 = NextionDriver's DataFilesPath      #
#     (/usr/local/etc/), Pi-Star 5 = TGIFSpot              #
#   - the repo tag comes from TGIFSpot/tag.txt only,       #
#     written by gitcopy.sh (install) and PreparePost.sh   #
#     (posting machine): main-2026-12-22-A ...             #
############################################################
DIR=/home/pi-star/TGIFSpot
TFT=NX4832K035.tft

# Pi-Star 4: /etc/mmdvmhost is a file with a [NextionDriver] section
FDIR=$DIR
if [ -f /etc/mmdvmhost ]; then
    p=$(sed -n '/^\[NextionDriver\]/,/^\[/s/^DataFilesPath=//p' /etc/mmdvmhost | tr -d '\r' | sed 's,/$,,')
    [ -n "$p" ] && [ -d "$p" ] && FDIR=$p
fi

if [ ! -f "$FDIR/$TFT" ]; then
    echo "No TFT File Available to Flash - Try Again"
    exit 0
fi

tag=$(head -1 "$DIR/tag.txt" 2>/dev/null)
[ -n "$tag" ] || tag="none"

# the TFT's own date: shows a TFT sent by hand (send-tft) after the last post/install.
# The answer must start with NX4832K035: the Flash page checks those 10 characters.
when=$(date -r "$FDIR/$TFT" '+%Y-%m-%d %H:%M' 2>/dev/null)
printf '%s %s\\r Repo Tag: %s\n' "$TFT" "${when:-Found!}" "$tag"
