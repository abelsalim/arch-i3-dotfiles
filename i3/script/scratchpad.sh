#!/usr/bin/env bash
set -euo pipefail

# Lança o terminal dedicado se ainda não existir na árvore do i3
if ! i3-msg -t get_tree | grep -q '"class":"scratchpad"'; then
    nohup kitty -1 --class scratchpad >/dev/null 2>&1 &

    # Aguarda o i3 gerenciar e mover a janela via for_window (até 2s)
    for _ in $(seq 1 40); do
        if i3-msg -t get_tree | grep -q '"class":"scratchpad"'; then
            sleep 0.05
            break
        fi
        sleep 0.05
    done
fi

i3-msg '[class="scratchpad"] scratchpad show, resize set 80 ppt 85 ppt, move position center' >/dev/null
