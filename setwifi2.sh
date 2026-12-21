#!/bin/sh
##############################################################
# setwifi2.sh                                                #
# Build /etc/wpa_supplicant/wpa_supplicant.conf from the     #
# profiles in /home/pi-star/TGIFSpot/profiles/wifiprofiles.ini
# Sections [Profile0]..[Profile4], keys:                     #
#   ssid, password, priority, id_str                         #
# Profiles with no ssid are skipped.                         #
# Profiles with no password are written as open networks.    #
#                                                            #
# KF6S                                            07-04-2019 #
##############################################################

INI="/home/pi-star/TGIFSpot/profiles/wifiprofiles.ini"
#WPA_FILE="/etc/wpa_supplicant/wpa_supplicant.conf"
WPA_FILE="/home/pi-star/TGIFSpot/profiles/wpa_supplicant.conf"

TMP_FILE="${WPA_FILE}.new"

# Must be root (works in dash and bash)
if [ "$(id -u)" -ne 0 ]; then
    echo "Please run this script as root (using sudo)"
    exit 1
fi

if [ ! -r "$INI" ]; then
    echo "Supplicant file was not created! ($INI not found)"
    exit 1
fi

# get_val SECTION KEY -> value of KEY inside [SECTION] only
get_val() {
    awk -v sec="[$1]" -v key="$2" '
        { sub(/\r$/, "") }
        /^[ \t]*\[/ { s = $0; gsub(/[ \t]/, "", s); insec = (s == sec); next }
        insec && $0 ~ "^[ \t]*" key "[ \t]*=" {
            sub(/^[^=]*=[ \t]*/, ""); print; exit
        }' "$INI"
}

# Remember whether / was read-only so we can put it back
was_ro=0
awk '$2 == "/" { print $4 }' /proc/mounts | grep -qE '(^|,)ro(,|$)' && was_ro=1
mount -o remount,rw /

count=0
{
    printf '%s\n' \
        "ctrl_interface=DIR=/var/run/wpa_supplicant GROUP=netdev" \
        "update_config=1" \
        "ap_scan=1" \
        "fast_reauth=1" \
        "country=US" \
        ""

    for n in 0 1 2 3 4; do
        ssid=$(get_val "Profile$n" ssid)
        [ -z "$ssid" ] && continue

        psk=$(get_val "Profile$n" password)
        prio=$(get_val "Profile$n" priority)
        idstr=$(get_val "Profile$n" id_str)

        # priority must be a number
        case "$prio" in ''|*[!0-9]*) prio=0 ;; esac

        # Validate the password length
        if [ -n "$psk" ]; then
            len=${#psk}
            if [ "$len" -eq 64 ] && ! printf '%s' "$psk" | grep -q '[^0-9A-Fa-f]'; then
                psk_line="psk=$psk"                  # 64-hex raw key, no quotes
            elif [ "$len" -ge 8 ] && [ "$len" -le 63 ]; then
                psk_line="psk=\"$psk\""
            else
                echo "Profile$n ($ssid): password must be 8-63 chars - skipped" >&2
                continue
            fi
        else
            psk_line="key_mgmt=NONE"                 # open network
        fi

        printf 'network={\n'
        printf '        ssid="%s"\n' "$ssid"
        printf '        %s\n' "$psk_line"
        [ -n "$idstr" ] && printf '        id_str="%s"\n' "$idstr"
        printf '        priority=%s\n' "$prio"
        printf '        scan_ssid=0\n'
        printf '}\n\n'
        count=$((count + 1))
    done
} > "$TMP_FILE"

if [ "$count" -gt 0 ] && [ -s "$TMP_FILE" ]; then
    [ -f "$WPA_FILE" ] && cp -p "$WPA_FILE" "${WPA_FILE}.bak"
    chmod 600 "$TMP_FILE"
    mv -f "$TMP_FILE" "$WPA_FILE"
    sync
    echo "Supplicant file was created!"
    status=0
else
    rm -f "$TMP_FILE"
    echo "Supplicant file was not created! (no valid profiles - existing file kept)"
    status=1
fi

[ "$was_ro" -eq 1 ] && mount -o remount,ro /

# Uncomment to apply without a reboot:
# wpa_cli -i wlan0 reconfigure >/dev/null 2>&1

exit $status
