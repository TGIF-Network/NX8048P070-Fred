#!/bin/sh
#########################################################
#  Support for Nextion screen, get celsius temp from    #
#  thermal zone zero on RPi and convert to fahrenheit   # 
#  Return both for display                              #
#  KF6S                                     04-10-2019  #
#########################################################

RAW=$(cat /sys/class/thermal/thermal_zone0/temp)
TEMP=$(awk "BEGIN {
    C=$RAW/1000
    F=(C*9/5)+32
    printf \"%.1fC|%.1fF\", C, F
}")
echo "$TEMP"





