#!/bin/sh
####################################################################
#  getdstarref.sh: the D-Star reflector the hotspot is linked to   #
#  now (also during RF calls, whose header has no "via").          #
#                                                                  #
#  Prints one line:                                                #
#     DCS672 E        linked to that reflector                     #
#     Linking DCS672 E                                             #
#     Not linked                                                   #
#     Unknown         no D-Star link status found                  #
#                                                                  #
#  From MMDVMHost's own line, newest log first:                    #
#   M: ... D-Star link status set to "Linked to DCS672 E  "        #
#  Pi-Star 5 writes no log files: there it prints Unknown, and     #
#  WB3IHY's screen listener answers in its place.                  #
#                                                                  #
#  VE3RD 2020-05-03                                                #
#  VE3RD 2026-12-25: the current link, not the last network call;  #
#                    plain sh, Pi-Star 4 and 5, changes nothing    #
####################################################################
LOGS=/var/log/pi-star

st=""
for f in $(ls -t "$LOGS"/MMDVM-*.log 2>/dev/null); do
    st=$(grep -h 'D-Star link status set to' "$f" 2>/dev/null | tail -n 1)
    [ -n "$st" ] && break
done

# the text between the quotes, spaces trimmed
st=$(printf '%s\n' "$st" | sed -n 's/.*link status set to "\(.*\)".*/\1/p' | sed 's/^ *//; s/ *$//; s/  */ /g')

case "$st" in
    "")             echo "Unknown" ;;
    "Linked to "*)  echo "${st#Linked to }" ;;
    "Linking to "*) echo "Linking ${st#Linking to }" ;;
    *)              echo "$st" ;;
esac
exit 0
