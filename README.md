# NX8048P070: TGIF Nextion screen, 7 inch

The TGIF hotspot screen for the 7" Nextion **NX8048P070** (800 x 480).
It is the 3.5" screen (TGIF-Network/NX4832K035-PS45) made larger: the same
pages, buttons and scripts, scaled to the 7" display. Each release here
matches the 3.5" release of the same date.

Works on Pi-Star 4 and Pi-Star 5.

## What is in it

- `NX8048P070.tft`: the screen file
- the TGIFSpot scripts the screen uses, the same as in the 3.5" package

## Update from the screen

1. On the Nextion Params page press **Update Scripts Dir** and wait two minutes.
2. On the Flash page press **GIT Copy EA7KDO Upgrade**.
3. Wait for the green **OK to Flash** button. The bottom line shows the
   release (Repo Tag).
4. Press **OK to Flash**. Do not unplug the hotspot while the screen loads.

On Pi-Star 4 without the new screen loader, the first load can take about
20 minutes. Later loads are much faster.

## Install from the command line (ssh)

Log in to the hotspot and type this one line:

    cd /tmp && wget -q https://raw.githubusercontent.com/TGIF-Network/Scripts/main/tgif-install.sh && sudo sh tgif-install.sh NX8048P070

Then answer the questions. It brings the Scripts folder up to date, installs
this package into /home/pi-star/TGIFSpot, and loads the screen. Your profiles
and colours are kept.

## Releases

Releases are tagged by date, like `2026-12-26-A`. An Upgrade installs the
newest tag.
