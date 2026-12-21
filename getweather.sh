#!/bin/sh
############################################################
#  getweather.sh - current local weather for the Nextion   #
#  Pi-Star 4 and Pi-Star 5                                 #
#                                                          #
#  Usage: getweather.sh [C|F]                              #
#    no argument: F for US call signs, C for all others    #
#                                                          #
#  Answer (one line):                                      #
#  temp|unit|conditions|humidity|wind|windunit|winddir|    #
#  feelslike|code|day|location|time                        #
#    code = WMO weather code (for the icon), day = 1 or 0  #
#  Errors: NA|NA|<reason>                                  #
#                                                          #
#  Source: Open-Meteo (free, no key, non-commercial use,   #
#  CC BY 4.0: show "Weather data by Open-Meteo.com").      #
#  Cached 30 minutes in /tmp. Location is rounded to 2     #
#  decimals (about 1 km) before it is sent.                #
#  VE3RD 2026-12-20                                        #
############################################################

# --- where the hotspot keeps its location ---
# Pi-Star 4: /etc/mmdvmhost  Pi-Star 5: /etc/pistar-mcp/pistar-mcp.ini
getval() {   # getval key  -> first key=value found (case ignored)
  for f in /etc/mmdvmhost /etc/pistar-mcp/pistar-mcp.ini; do
    [ -r "$f" ] || continue
    v=$(grep -i -m1 "^$1=" "$f" | cut -d= -f2- | tr -d '"\r')
    [ -n "$v" ] && { echo "$v"; return; }
  done
}

lat=$(getval latitude)
lon=$(getval longitude)
loc=$(getval location)

case "$lat$lon" in
  ""|*[!0-9.+-]*) echo "NA|NA|No location set"; exit 0 ;;
esac
if awk -v a="$lat" -v b="$lon" 'BEGIN{exit !(a+0==0 && b+0==0)}'; then
  echo "NA|NA|No location set"; exit 0
fi
# privacy: send only 2 decimals (about 1 km) - Open-Meteo keeps request logs 90 days
lat=$(awk -v a="$lat" 'BEGIN{printf "%.2f", a}')
lon=$(awk -v a="$lon" 'BEGIN{printf "%.2f", a}')

# --- units ---
unit=$(echo "$1" | tr 'cf' 'CF')
if [ "$unit" != "C" ] && [ "$unit" != "F" ]; then
  call=""
  for f in /etc/mmdvmhost /etc/mmdvmhost/MMDVM-Host.ini; do
    [ -f "$f" ] && [ -r "$f" ] && { call=$(grep -m1 '^Callsign=' "$f" | cut -d= -f2 | tr -d '\r'); break; }
  done
  case "$call" in
    [KNWkmw]*|[Aa][A-La-l]*) unit=F ;;
    *) unit=C ;;
  esac
fi
if [ "$unit" = "F" ]; then
  q="&temperature_unit=fahrenheit&wind_speed_unit=mph"; wu="mph"
else
  q="&wind_speed_unit=kmh"; wu="km/h"
fi

# --- cache ---
cache=/tmp/getweather.$unit
if [ -s "$cache" ] && [ -n "$(find "$cache" -mmin -30 2>/dev/null)" ]; then
  cat "$cache"; exit 0
fi

url="https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,is_day&timezone=auto$q"

if command -v curl >/dev/null 2>&1; then
  json=$(curl -s -m 10 "$url")
else
  json=$(wget -q -T 10 -O- "$url" 2>/dev/null)
fi

line=$(echo "$json" | awk -v u="$unit" -v wu="$wu" -v loc="$loc" '
{
  s = $0
  i = index(s, "\"current\":{"); if (!i) exit 1
  s = substr(s, i + 11); sub(/}.*/, "", s)
  n = split(s, kv, ",")
  for (j = 1; j <= n; j++) {
    split(kv[j], p, ":"); k = p[1]; gsub(/"/, "", k)
    v = substr(kv[j], length(p[1]) + 2); gsub(/"/, "", v)
    c[k] = v
  }
  if (c["temperature_2m"] == "") exit 1
  w = c["weather_code"] + 0
  if (w == 0) t = "Clear"
  else if (w == 1) t = "Mainly clear"
  else if (w == 2) t = "Partly cloudy"
  else if (w == 3) t = "Overcast"
  else if (w == 45 || w == 48) t = "Fog"
  else if (w >= 51 && w <= 55) t = "Drizzle"
  else if (w == 56 || w == 57) t = "Freezing drizzle"
  else if (w == 61) t = "Light rain"
  else if (w == 63) t = "Rain"
  else if (w == 65) t = "Heavy rain"
  else if (w == 66 || w == 67) t = "Freezing rain"
  else if (w == 71) t = "Light snow"
  else if (w == 73) t = "Snow"
  else if (w == 75) t = "Heavy snow"
  else if (w == 77) t = "Snow grains"
  else if (w >= 80 && w <= 82) t = "Showers"
  else if (w == 85 || w == 86) t = "Snow showers"
  else if (w == 95) t = "Thunderstorm"
  else if (w == 96 || w == 99) t = "T-storm, hail"
  else t = "Unknown"
  split("N NE E SE S SW W NW", d, " ")
  dir = d[int((c["wind_direction_10m"] + 22.5) / 45) % 8 + 1]
  tm = c["time"]; sub(/.*T/, "", tm)
  printf "%d|%s|%s|%s|%d|%s|%s|%d|%d|%s|%s|%s\n", \
    r(c["temperature_2m"]), u, t, c["relative_humidity_2m"], r(c["wind_speed_10m"]), wu, dir, \
    r(c["apparent_temperature"]), w, c["is_day"], loc, tm
}
function r(x) { x += 0; return (x < 0) ? -int(-x + 0.5) : int(x + 0.5) }')

if [ -n "$line" ]; then
  echo "$line" > "$cache" 2>/dev/null
  echo "$line"
elif [ -s "$cache" ]; then
  cat "$cache"          # offline: last good answer
else
  echo "NA|NA|Weather not available"
fi
exit 0
