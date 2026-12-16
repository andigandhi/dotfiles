#!/usr/bin/env zsh

# Maximale Wartezeit in Sekunden (hart begrenzt)
TIMEOUT=1

# Sensor-ID
SENSOR="sensor.inverter_ac_power"

# Hintergrundprozess starten
VALUE=$(timeout $TIMEOUT hass-cli -o json state get "$SENSOR" 2>/dev/null | jq -r '.[0].state')

if [[ -n "$VALUE" && "$VALUE" != "null" && "$VALUE" != "unknown" ]]; then
  echo "⚡ Inverter Leistung: ${VALUE} W"
fi
