#!/bin/sh
############################################################
#  checkfortft.sh: is there a TFT ready to flash?          #
#  VE3RD                                     2019-11-17    #
#  VE3RD  repo clone used when its TFT = TGIFSpot's  2026-12-21 #
############################################################
DIR=/home/pi-star/TGIFSpot
FILE=$DIR/NX4832K035.tft

if [ ! -f "$FILE" ]; then
    echo "No TFT File Available to Flash - Try Again"
    exit 0
fi

# gitcopy.sh writes the tag here; TGIFSpot has no .git
tag=$(head -1 "$DIR/tag.txt" 2>/dev/null)
[ -n "$tag" ] || tag="none"

# Phil's posting machine: TGIFSpot is the working folder (not installed by gitcopy),
# so ask the git clone instead -- but only if its TFT is the one in TGIFSpot.
# "(not posted)" = the clone has changes that are not on GitHub yet.
# GIT_OPTIONAL_LOCKS=0: read only, never writes .git (this runs with sudo).
REPO=/home/pi-star/NX4832K035-P45
if [ -d "$REPO/.git" ] && command -v git >/dev/null 2>&1 && cmp -s "$FILE" "$REPO/NX4832K035.tft"; then
    t=$(GIT_OPTIONAL_LOCKS=0 git -c safe.directory="$REPO" -C "$REPO" describe --tags --always --dirty=" (not posted)" 2>/dev/null)
    [ -n "$t" ] && tag=$t
fi
printf '%s\\r Repo Tag: %s\n' "NX4832K035.tft File Found!" "$tag"
