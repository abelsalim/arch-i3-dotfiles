#!/usr/bin/env bash

# Extrai o ID do WhatsApp Web direto da linha do app no firefoxpwa
SITE_ID="$(firefoxpwa profile list 2>/dev/null | grep -i "^- WhatsApp Web:" | grep -oE '01[0-9A-Z]{24}' | head -n1)"

if [ -z "$SITE_ID" ]; then
    notify-send -u critical "WhatsApp Web PWA" "Site não encontrado no firefoxpwa."
    exit 1
fi

CLASS="FFPWA-$SITE_ID"

# Só lança se ainda não houver janela aberta para esse PWA na árvore do i3
if ! i3-msg -t get_tree | grep -q "\"class\":\"$CLASS\""; then
    nohup firefoxpwa site launch "$SITE_ID" >/dev/null 2>&1 &
fi
