#!/bin/sh
####################################################################
#  Rest pi-star password raspberry not acceptable                  #
#                                                                  #
#  VE3RD                                             2025-04-02    #
####################################################################
set -o errexit

sudo mount -o remount,rw /

# Function to decode a Base64 string
decode_string() {
    local input="$1"
    echo -n "$input" | base64 -d
}

encrypted=$(sudo cat /home/pi-star/TGIFSpot/profiles/pspass 2>/dev/null || true)
if [ -z "$encrypted" ]; then

 echo "No Password File Found"
 exit
fi

decrypted=$(decode_string "$encrypted")
#if [ "$decrypted" == "raspberry" ]; then
#	echo "Sorry: PW= raspbery not Accepted\rPlease select another password"
#	exit
#fi

echo "Pi-star Password is now $decrypted"


echo "pi-star:$decrypted" | sudo chpasswd
