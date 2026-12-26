#!/bin/sh
####################################################################
#  startorder.sh: start NextionDriver before MMDVMHost             #
#  mmdvmhost.service says Requires=nextiondriver.service, but      #
#  without After= systemd starts both at once, and MMDVMHost       #
#  usually wins. This adds After=nextiondriver.service in a        #
#  drop-in under /etc/systemd/system (kept by Pi-Star updates).    #
#  Pi-Star 5 (no NextionDriver / no systemd): nothing to do.       #
#  Same file, same paths on Pi-Star 4 and Pi-Star 5.               #
#                                                                  #
#  sudo /home/pi-star/TGIFSpot/startorder.sh          install      #
#  sudo /home/pi-star/TGIFSpot/startorder.sh remove   take it out  #
#  ... VE3RD 2026-12-22                                            #
####################################################################
D=/etc/systemd/system/mmdvmhost.service.d
F=$D/10-nextiondriver-first.conf

if ! command -v systemctl >/dev/null 2>&1 || ! systemctl cat nextiondriver.service >/dev/null 2>&1; then
    echo "No NextionDriver service here (Pi-Star 5?): nothing to do"
    exit 0
fi
if [ "$(id -u)" != "0" ]; then
    echo "Run with sudo"
    exit 1
fi

# Pi-Star 4 runs read-only
mount -o remount,rw / 2>/dev/null

if [ "$1" = "remove" ]; then
    rm -f "$F"
    rmdir "$D" 2>/dev/null
    systemctl daemon-reload
    echo "Removed: MMDVMHost and NextionDriver start in any order again"
    exit 0
fi

mkdir -p "$D" || exit 1
cat > "$F" <<'EOF'
# startorder.sh (TGIFSpot): MMDVMHost waits until NextionDriver has started
[Unit]
After=nextiondriver.service
EOF
systemctl daemon-reload || exit 1
echo "MMDVMHost now starts after NextionDriver:"
systemctl show -p After mmdvmhost.service | tr ' ' '\n' | grep -i nextion
echo "Takes effect at the next boot."
