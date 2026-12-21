#!/bin/sh
#################################################
#  Get Last Heard Network from DMRGateway       #
#  and the other gateways                       #
#                                               #
#  Reply: MODE|Network|GW:n                     #
#    DMR|TGIF_NETWORK4|GW:4   (via DMRGateway)  #
#    DMR|TGIF_Network|NA      (direct master)   #
#    D-Star|DCS672 E|NA                         #
#    YSF|3916 NETS|NA                           #
#    P25|TG31672|NA   NXDN|31672|NA             #
#    NA|NA|NA   no transmission in the logs yet #
#    StartUp    no MMDVMHost log                #
#    Log Full-Reboot                            #
#                                               #
#  VE3RD                        2020-11-29      #
#  rewritten                    2026-12-18      #
#################################################
logs=/var/log/pi-star

# config files: Pi-Star 4 name first, Pi-Star 5 name second
pick() { for f in "$@"; do [ -f "$f" ] && { echo "$f"; return; }; done; }
cfg_mmdvm=$(pick /etc/mmdvmhost /etc/mmdvmhost/MMDVM-Host.ini)
cfg_dmrgw=$(pick /etc/dmrgateway /etc/dmrclients/DMRGateway.ini)
cfg_ysfgw=$(pick /etc/ysfgateway /etc/ysfclients/YSFGateway.ini)
cfg_nxdngw=$(pick /etc/nxdngateway /etc/nxdnclients/NXDNGateway.ini)

# get FILE SECTION KEY: value of KEY in [SECTION] only, split on the first "="
get()
{
    [ -n "$1" ] && [ -r "$1" ] || return 0
    awk -v s="[$2]" -v k="$3" '
        { sub(/\r$/, "") }
        /^\[/ { h = $0; sub(/[ \t]+$/, "", h); insec = (h == s); next }
        insec {
            i = index($0, "="); if (i == 0) next
            key = substr($0, 1, i - 1); gsub(/^[ \t]+|[ \t]+$/, "", key)
            if (key != k) next
            v = substr($0, i + 1); gsub(/^[ \t]+|[ \t]+$/, "", v); gsub(/"/, "", v)
            print v; exit
        }' "$1"
}
upper() { tr '[:lower:]' '[:upper:]'; }

# log partition full?
pc=$(df -P /var/log 2>/dev/null | awk 'NR == 2 { print $5 }')
if [ "$pc" = "100%" ]; then
    echo "Log Full-Reboot"
    exit 0
fi

# MMDVMHost logs, newest last
mlogs=$(ls -1 "$logs"/MMDVM-*.log 2>/dev/null)
if [ -z "$mlogs" ]; then
    echo "StartUp"
    exit 0
fi

# last line matching a pattern, searching the newest log first
# (so after midnight the last call from yesterday is still found)
lastline()
{
    for f in $(echo "$mlogs" | sort -r); do
        l=$(sudo grep -E "$1" "$f" | tail -n 1)
        [ -n "$l" ] && { echo "$l"; return; }
    done
}

line=$(lastline 'transmission')
nMode=$(echo "$line" | cut -d " " -f 4 | cut -d "," -f 1)

case "$nMode" in
DMR)
    Addr=$(get "$cfg_mmdvm" "DMR Network" Address)
    [ -z "$Addr" ] && Addr=$(get "$cfg_mmdvm" "DMR Network" GatewayAddress)
    if [ "$Addr" = "127.0.0.1" ]; then
        # through DMRGateway: network number from its last "Net N" line
        gl=$(ls -1 "$logs"/DMRGateway-*.log 2>/dev/null | sort -r)
        NetNum=""
        for f in $gl; do
            NetNum=$(sudo grep -E ' Net [0-9]+' "$f" | tail -n 1 | sed -E 's/.* Net ([0-9]+).*/\1/')
            [ -n "$NetNum" ] && break
        done
        if [ -n "$NetNum" ]; then
            NName=$(get "$cfg_dmrgw" "DMR Network $NetNum" Name | upper)
            echo "DMR|${NName:-NA}|GW:$NetNum"
        else
            echo "DMR|DMRGATEWAY|NA"
        fi
    else
        # direct to a master: its name from DMR_Hosts.txt
        ms=$(awk -v a="$Addr" '!/^#/ { for (i = 2; i <= NF; i++) if ($i == a) n = $1 } END { print n }' \
             /usr/local/etc/DMR_Hosts.txt 2>/dev/null)
        echo "DMR|${ms:-$Addr}|NA"
    fi
    ;;
D-Star)
    ref=$(lastline 'D-Star, .* via ' | sed -E 's/.* via +//; s/[[:space:]]+$//')
    echo "D-Star|${ref:-NA}|NA"
    ;;
YSF)
    tg=$(get "$cfg_ysfgw" Network Startup)
    server=$(awk -F';' -v n="$tg" '$2 == n { print $3; exit }' /usr/local/etc/YSFHosts.txt 2>/dev/null \
             | cut -d "." -f 1 | upper)
    [ -z "$server" ] && server=$(echo "$tg" | upper)     # e.g. YSF2DMR, not in YSFHosts
    echo "YSF|${server:-NA}|NA"
    ;;
P25)
    tg=$(lastline 'P25, .*end of transmission.* to TG [0-9]+' | sed -E 's/.* to TG ([0-9]+).*/\1/')
    host=$(awk -v t="$tg" '$1 == t { print $2; exit }' \
           /usr/local/etc/P25HostsLocal.txt /usr/local/etc/P25Hosts.txt 2>/dev/null)
    server=$(echo "$host" | cut -d "." -f 1 | upper)
    case "$server" in ''|*[!0-9]*) ;; *) server="TG$tg" ;; esac   # IP address: show the TG
    echo "P25|${server:-NA}|NA"
    ;;
NXDN)
    tg=$(lastline 'NXDN, .*transmission.* to TG [0-9]+' | sed -E 's/.* to TG ([0-9]+).*/\1/')
    [ -z "$tg" ] && tg=$(get "$cfg_nxdngw" Network Static | cut -d "," -f 1)
    echo "NXDN|${tg:-NA}|NA"
    ;;
M17)
    echo "M17|NA|NA"
    ;;
*)
    echo "NA|NA|NA"
    ;;
esac
