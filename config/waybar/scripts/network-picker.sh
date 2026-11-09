#!/usr/bin/env bash
# waybar network click :: LCARS wifi picker
# fuzzel (dmenu mode) + nmcli — themed like the launcher, no applet, no extra daemon.
# Connected  -> offer disconnect / network change
# Disconnected -> scan, pick, connect (asks for a key for new networks only)
set -euo pipefail

# nmcli übersetzt seine Felder (»ja/nein«, »verbunden«) nach der System-Locale.
# nmcli-Aufrufe, deren Output wir parsen, laufen deshalb in der C-Locale.
# (WICHTIG: kein globales export LC_ALL=C — sonst hält fuzzel sein »❯«-Prompt
# nicht mehr für gültigen String und bricht mit config-Fehler ab.)
nm() { LC_ALL=C LANG=C nmcli "$@"; }

DEV=wlp1s0

pick_ssid() {
	local list ssid
	list=$(nmcli -t -f SSID,SIGNAL device wifi list --rescan auto | awk -F: \
		'$1!="" && !seen[$1]++ {printf "%s  (%s%%)\n", $1, $2}' | head -20)
	[[ -z $list ]] && { notify-send "LCARS NETWORK" "Keine Netzwerke gefunden" 2>/dev/null; return; }
	ssid=$(printf '%s\n' "$list" | fuzzel --dmenu --prompt "WLAN: " --width 44 --lines 10 --no-run | sed -E 's/ \([0-9]+%\)$//')
	[[ -z $ssid ]] && return
	connect "$ssid"
}

connect() { # $1 = SSID, reuse saved profile if any
	local ssid=$1 prof key
	prof=$(nmcli -t -f NAME,TYPE connection show | awk -F: -v s="$ssid" \
		'$2=="802-11-wireless"{c[s]=$1} END{print c[s]}' | head -1)
	if [[ -n $prof ]]; then
		nmcli connection up "$prof" \
			&& notify-send "LCARS NETWORK" "Verbunden: $ssid" 2>/dev/null && return
		notify-send "LCARS NETWORK" "Verbindung fehlgeschlagen: $ssid" 2>/dev/null
		return
	fi
	# brandneues Netzwerk: PSK abfragen (fuzzel -P versteckt die Eingabe)
	key=$(printf '' | fuzzel --dmenu -P --prompt "Schlüssel für ${ssid}: " --width 44 --no-run) || return
	[[ -z $key ]] && return
	nmcli device wifi connect "$ssid" password "$key" \
		&& notify-send "LCARS NETWORK" "Verbunden: $ssid" 2>/dev/null \
		|| notify-send "LCARS NETWORK" "Verbindung fehlgeschlagen: $ssid" 2>/dev/null
}

state=$(nmcli -t -f DEVICE,TYPE,STATE device status | awk -F: -v d="$DEV" '$1==d{print $3}')

if [[ $state == connected ]]; then
	ssid=$(nm -t -f active,ssid dev wifi | awk -F: '$1=="yes"{print $2; exit}')
	choice=$(printf 'Trennen von %s\nAnderes Netzwerk…\n' "${ssid:-$DEV}" \
		| fuzzel --dmenu --prompt "Netz: " --width 44 --lines 10 --no-run)
	case $choice in
		Trennen*) nmcli device disconnect "$DEV" ;;
		Anderes*) pick_ssid ;;
		*) exit 0 ;;
	esac
else
	pick_ssid
fi
