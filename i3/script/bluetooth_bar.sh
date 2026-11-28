#!/usr/bin/env bash

if bluetoothctl show | grep -q "Powered: no"; then
    echo "BT OFF"
    exit 0
fi

# Captura dinamicamente o primeiro dispositivo conectado
CONNECTED=$(bluetoothctl devices Connected | head -n 1)

if [[ -z "$CONNECTED" ]]; then
    echo "BT ON"
    exit 0
fi

MAC=$(echo "$CONNECTED" | awk '{print $2}')
NAME=$(echo "$CONNECTED" | cut -d ' ' -f 3-)
BATTERY=$(bluetoothctl info "$MAC" | awk -F '[()]' '/Battery Percentage/ {print $2}')

if [[ -n "$BATTERY" ]]; then
    echo "🎧 $NAME ${BATTERY}%"
else
    echo "🎧 $NAME"
fi
