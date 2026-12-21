#!/bin/sh
############################################################
#  Get WiFi Profile from wifiprofiles.ini                  #
#  Returns: profile|ssid|password|priority|id_str          #
#  VE3RD                                     2025-03-14    #
############################################################
INI=/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini
[ -z "$1" ] && exit 0

pnum=$(printf '%s' "$1" | sed 's/^0*//'); pnum=${pnum:-0}

awk -v sec="[Profile$pnum]" -v id="$1" '
{ sub(/\r$/, "") }
/^[ \t]*\[/ { s = $0; gsub(/[ \t]/, "", s); insec = (s == sec); next }
insec && (p = index($0, "=")) {
    k = substr($0, 1, p - 1); gsub(/[ \t]/, "", k)
    v = substr($0, p + 1);    sub(/^[ \t]+/, "", v)
    if (!(k in val)) val[k] = v
}
END { printf "%s|%s|%s|%s|%s\n", id, val["ssid"], val["password"], val["priority"], val["id_str"] }
' "$INI"
