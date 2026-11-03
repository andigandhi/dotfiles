#!/usr/bin/env bash

# Waybar custom module script for WireGuard VPN status
# Shows VPN connection state with interface name and endpoint
#
# Usage:
#   vpn-wireguard.sh          -> print JSON status for waybar
#   vpn-wireguard.sh toggle   -> bring the WireGuard connection up/down

VPN_CONNECTION="${VPN_CONNECTION:-wg-fritzbox}"

if [ "${1:-}" = "toggle" ]; then
    if nmcli -t connection show --active 2>/dev/null |
       cut -d: -f1 | grep -qx "$VPN_CONNECTION"; then
        nmcli connection down "$VPN_CONNECTION"
    else
        nmcli connection up "$VPN_CONNECTION"
    fi
    rc=$?
    # nmcli blocks until the state actually changed; now ping waybar to
    # re-run this module immediately (module config: "signals": [1]).
    pkill -RTMIN+1 waybar 2>/dev/null || true
    exit $rc
fi

# Escape a string for use in a JSON string value
json_escape() {
    local input="$1"
    # Must escape backslash first, then double quotes, then control chars
    input="${input//\\/\\\\}"
    input="${input//\"/\\\"}"
    input="${input//$'\n'/\\n}"
    input="${input//$'\r'/\\r}"
    input="${input//$'\t'/\\t}"
    printf '%s' "$input"
}

TOOLTIP=""
CLASS=""
TEXT=""

# Check if wg command is available
if ! command -v wg &>/dev/null; then
    TEXT="󱗆"
    CLASS="vpn-missing"
    TOOLTIP="WireGuard is not installed"
else
    # Get all active WireGuard interfaces
    INTERFACES=$(wg show interfaces 2>/dev/null)

    if [ -z "$INTERFACES" ]; then
        # No active VPN connection
        TEXT="󰌺"
        CLASS="vpn-disconnected"
        TOOLTIP="VPN: Disconnected"
    else
        # At least one interface is active
        # Use the first active interface for display
        IFACE=$(echo "$INTERFACES" | awk '{print $1}')
        ENDPOINT=$(wg show "$IFACE" endpoints 2>/dev/null | awk '{print $2}')
        LATEST_HANDSHAKE=$(wg show "$IFACE" latest-handshakes 2>/dev/null | awk '{print $2}')
        TRANSFER_RX=$(wg show "$IFACE" transfer 2>/dev/null | awk '{print $2, $3}')
        TRANSFER_TX=$(wg show "$IFACE" transfer 2>/dev/null | awk '{print $5, $6}')
        ALLOWED_IPS=$(wg show "$IFACE" allowed-ips 2>/dev/null | head -1 | awk '{$1=""; print $0}' | sed 's/^[ \t]*//')

        # Format handshake time
        if [ -n "$LATEST_HANDSHAKE" ] && [ "$LATEST_HANDSHAKE" != "0" ]; then
            NOW=$(date +%s)
            DIFF=$((NOW - LATEST_HANDSHAKE))
            if [ $DIFF -lt 60 ]; then
                HANDSHAKE_INFO="${DIFF}s ago"
            elif [ $DIFF -lt 3600 ]; then
                HANDSHAKE_INFO="$((DIFF / 60))m ago"
            else
                HANDSHAKE_INFO="$((DIFF / 3600))h ago"
            fi
        else
            HANDSHAKE_INFO="never"
        fi

        TEXT="󰖂 ${IFACE}"
        CLASS="vpn-connected"

        TOOLTIP=$(cat <<EOF
VPN: Connected
Interface: ${IFACE}
Endpoint: ${ENDPOINT:-"N/A"}
Allowed IPs: ${ALLOWED_IPS:-"N/A"}
Handshake: ${HANDSHAKE_INFO}
RX: ${TRANSFER_RX:-"0 B"}
TX: ${TRANSFER_TX:-"0 B"}
EOF
)

        # Check handshake freshness (warn if older than 3 minutes)
        if [ -n "$LATEST_HANDSHAKE" ] && [ "$LATEST_HANDSHAKE" != "0" ]; then
            if [ $((NOW - LATEST_HANDSHAKE)) -gt 180 ]; then
                CLASS="vpn-stale"
                TEXT="󰖂 ${IFACE}"
            fi
        fi
    fi
fi

# Output JSON for Waybar custom module
printf '{"text": "%s", "class": "%s", "tooltip": "%s"}\n' \
    "$(json_escape "$TEXT")" \
    "$(json_escape "$CLASS")" \
    "$(json_escape "$TOOLTIP")"
