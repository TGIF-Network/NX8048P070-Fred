#!/bin/sh
############################################################
#  Set WiFi Profile in wifiprofiles.ini                    #
#  $1=profile# $2=ssid $3=password $4=priority $5=id_str   #
#  VE3RD                                      2025-03-14   #
############################################################
INI=/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini

pnum=$(printf '%s' "$1" | sed 's/^0*//'); pnum=${pnum:-0}
case "$pnum" in [0-4]) ;; *) echo "Bad profile number: $1"; exit 1 ;; esac

# Strip CR/LF: the screen sends back the trailing line break from getwifiprofile.sh
clean() { printf '%s' "$1" | tr -d '\r\n'; }
ssid=$(clean "$2")
password=$(clean "$3")
priority=$(clean "$4")
idstr=$(clean "$5")

case "$priority" in ''|*[!0-9]*) priority=$(( (10 - pnum) * 10 + pnum )) ;; esac

sudo mount -o remount,rw /

printf '%s|%s|%s|%s|%s||\n' "$1" "$ssid" "$password" "$priority" "$idstr" > /home/pi-star/test.log

# Values go in through the environment so awk does not touch backslashes
W_SSID=$ssid W_PASS=$password W_PRI=$priority W_ID=$idstr \
awk -v sec="[Profile$pnum]" '
# out(): print a line, but never two blank lines in a row
function out(line) {
    if (line == "" && lastblank) return
    print line; lastblank = (line == "")
}
function flush(   i, k) {
    for (i = 1; i <= 4; i++) { k = keys[i]; if (!(k in done)) out(k "=" val[k]) }
}
BEGIN {
    split("ssid password priority id_str", keys, " ")
    val["ssid"]     = ENVIRON["W_SSID"]
    val["password"] = ENVIRON["W_PASS"]
    val["priority"] = ENVIRON["W_PRI"]
    val["id_str"]   = ENVIRON["W_ID"]
}
{ sub(/\r$/, "") }
/^[ \t]*\[/ {
    if (insec) flush()
    s = $0; gsub(/[ \t]/, "", s); insec = (s == sec); if (insec) found = 1
    out($0); next
}
insec {
    for (i = 1; i <= 4; i++)
        if ($0 ~ "^[ \t]*" keys[i] "[ \t]*=") { out(keys[i] "=" val[keys[i]]); done[keys[i]] = 1; next }
}
{ out($0) }
END {
    if (insec) flush()
    else if (!found) { out(""); out(sec); flush() }
}' "$INI" > "$INI.new" && cat "$INI.new" > "$INI"
rm -f "$INI.new"
