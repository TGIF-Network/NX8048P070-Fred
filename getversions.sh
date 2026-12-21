#!/bin/sh
############################################################
#  Get  System Info from                                   #
#                                                          #
#  VE3RD                                       2025-02-07  #
############################################################
set -o errexit

m1=$(sudo MMDVMHost -v | cut -d ' ' -f3)
m1a=$(sudo MMDVMHost -v | cut -d ' ' -f5)
m2=$(sudo DMRGateway -v | cut -d ' ' -f3)
m2a=$(sudo DMRGateway -v | cut -d ' ' -f5)
m3=$(sudo NextionDriver -V | tr '\n' ' A' | cut -d ' ' -f4 | tr '\n' ' ')
printf '%s\\r%s|%s\\r%s|%s\n' "$m1" "$m1a" "$m2" "$m2a" "$m3"   # literal \r is the screen's line break

