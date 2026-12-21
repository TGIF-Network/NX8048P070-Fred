#!/bin/sh
#########################################################
#  Support for Nextion screen, get power quality        #
#  since last re-boot. Pass "P" for simple display of   #
#  only Power info or "ALL" for all known values.       #
#                                                       #
#  KF6S                                     05-18-2020  #
#########################################################

set -o errexit

if [ -z "$1" ]; then
roption="P"
else roption=$1
fi

#echo "Report Option:" "$roption"
op="Power Report"

if [ "$roption" = "P" ]; then
        hex=$(vcgencmd get_throttled | awk '{print substr( $0, 11, 200 ) }')
        if [ $(( $hex & 0x01 )) -ne 0 ]
                then ##echo "Under voltage detected"
		op="$op|Under Voltage Detected"
        fi

        if [ $(( $hex & 0x02 )) -ne 0 ]
                then ##echo "Arm frequency capped"
		op="$op|Arm Frequency Capped"
        fi

        if [ $(( $hex & 0x04 )) -ne 0 ]
                then ##echo "Currently throttled"
		op="$op|Currently throttled"
        fi

        if [ $(( $hex & 0x08 )) -ne 0 ]
                then ## echo "Soft temperature limit active"
		op="$op|Soft temperature limit active"
        fi

        if [ $(( $hex & 0x8000 )) -ne 0 ]
                then ##echo "Under voltage has occurred since last boot"
		op="$op|Under voltage has occurred since last boot"
        fi

        if [ $(( $hex & 0x10000 )) -ne 0 ]
	        then ##echo "Arm frequency capped has occurred"
        		op="$op|Arm frequency capped has occurred"
	fi

        if [ $(( $hex & 0x20000 )) -ne 0 ]
                then ##echo "Throttling has occurred"
		op="$op|Throttling has occurred"
        fi

        if [ $(( $hex & 0x40000 )) -ne 0 ]
                then ##echo "Soft temperature limit has occurred"
		op="$op|Soft temperature limit has occurred"
        fi

        if [ $(( $hex )) -eq 0 ]
                then ##echo "Power looks good since last re-boot!"
		op="$op|Power looks good since last re-boot"
        fi
echo "$op"
fi

if [ "$roption" = "ALL" ]; then
        echo "ARM cores:"
        vcgencmd measure_clock arm
        echo "VC4 scaler cores:"
        vcgencmd measure_clock core
        echo "H264 block:"
        vcgencmd measure_clock H264
        echo "Image Signal Processor:"
        vcgencmd measure_clock isp
        echo "3D block:"
        vcgencmd measure_clock v3d
        echo "UART:"
        vcgencmd measure_clock uart
        echo "PWM block (analogue audio output):"
        vcgencmd measure_clock pwm
        echo "SD card interface:"
        vcgencmd measure_clock emmc
        echo "Pixel valve:"
        vcgencmd measure_clock pixel
        echo "Analogue video encoder:"
        vcgencmd measure_clock vec
        echo "HDMI:"
        vcgencmd measure_clock hdmi
        echo "Display Peripheral Interface:"
        vcgencmd measure_clock dpi
        echo "Pixel value:"
        vcgencmd measure_clock pixel
        echo "Analogue video encoder:"
        vcgencmd measure_clock vec
        echo "HDMI:"
        vcgencmd measure_clock hdmi
        echo "Display Peripheral Interface:"
        vcgencmd measure_clock dpi
        echo "VC4 core voltage:"
        vcgencmd measure_volts core
        echo "SDRAM C:"
        vcgencmd measure_volts sdram_c
        echo "SDRAM I:"
        vcgencmd measure_volts sdram_i
        echo "SDRAM P:"
        vcgencmd measure_volts sdram_p
        echo "Temperature of the SoC on-board:"
        vcgencmd measure_temp
fi
