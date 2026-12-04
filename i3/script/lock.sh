#!/usr/bin/env bash

# Paleta Monokai Pro (RRGGBBAA)
BG="1E1E1EFF"
RING_IDLE="3E3D32FF"
RING_VER="F92672FF"
RING_WRONG="FD971FFF"
KEY_PRESS="F92672FF"
BSHL_PRESS="75715EFF"
TEXT="F8F8F2FF"
SUBTEXT="75715EFF"

exec i3lock \
    --nofork \
    --color="$BG" \
    --indicator \
    --radius=155 \
    --ring-width=9 \
    --inside-color="$BG" \
    --ring-color="$RING_IDLE" \
    --line-color="$TEXT" \
    --keyhl-color="$KEY_PRESS" \
    --bshl-color="$BSHL_PRESS" \
    --separator-color="$BG" \
    --insidever-color="$BG" \
    --ringver-color="$RING_VER" \
    --verif-color="$RING_VER" \
    --insidewrong-color="$BG" \
    --ringwrong-color="$RING_WRONG" \
    --wrong-color="$RING_WRONG" \
    --modif-color="$RING_WRONG" \
    --layout-font="JetBrains Mono" \
    --layout-size=13 \
    --clock \
    --time-str="%H:%M:%S" \
    --date-str="%a, %d/%m/%Y" \
    --time-font="JetBrains Mono" \
    --date-font="JetBrains Mono" \
    --verif-font="JetBrains Mono" \
    --wrong-font="JetBrains Mono" \
    --time-size=34 \
    --date-size=15 \
    --time-color="$TEXT" \
    --date-color="$SUBTEXT" \
    --verif-text="Verificando..." \
    --wrong-text="Senha incorreta" \
    --noinput-text="Vazio"
