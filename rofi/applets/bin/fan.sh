#!/usr/bin/env bash
source "$HOME/.config/rofi/applets/shared/theme.bash"
theme="$type/$style"

NBFC_BIN=$(command -v nbfc)
STATUS_OUT=$($NBFC_BIN status -a 2>/dev/null)

if [[ -z "$STATUS_OUT" ]]; then
    prompt="NitroSense"
    mesg="nbfc_service offline"
else
    temp=$(printf '%s\n' "$STATUS_OUT" | awk -F': ' '/^Temperature/ {printf "%.0f°C", $2; exit}')
    mode=$(printf '%s\n' "$STATUS_OUT" | awk -F': ' '/^Auto Control Enabled/ {print ($2 == "True" ? "Auto" : "Manual"); exit}')
    fans=$(printf '%s\n' "$STATUS_OUT" | awk -F': ' '
        /^Current Fan Speed/ {
            idx++
            tag = (idx == 1) ? "CPU" : "GPU"
            out = out sprintf("%s %.0f%% | ", tag, $2)
        }
        END { sub(/ \| $/, "", out); print out }
    ')
    prompt="CPU ${temp:-N/A} (${mode:-N/A})"
    mesg="${fans:-Sem leitura das ventoinhas}"
fi

opt_auto="󰗑  Automático"
opt_50="󰈐  50%"
opt_70="󰈐  70%"
opt_85="󰈐  85%"
opt_100="󰓅  100% (Máximo)"

rofi_cmd() {
    rofi -theme-str "listview {columns: 1; lines: 5;}" \
        -theme-str 'textbox-prompt-colon {str: "󰈐";}' \
        -dmenu -p "$prompt" -mesg "$mesg" -markup-rows -theme "${theme}"
}

chosen=$(printf '%s\n%s\n%s\n%s\n%s\n' "$opt_auto" "$opt_50" "$opt_70" "$opt_85" "$opt_100" | rofi_cmd)
[[ -z "$chosen" ]] && exit 0

set_fans() {
    local speed="$1" label="$2"
    if [[ "$speed" == "auto" ]]; then
        sudo -n "$NBFC_BIN" set -f 0 -a && sudo -n "$NBFC_BIN" set -f 1 -a
    else
        sudo -n "$NBFC_BIN" set -f 0 -s "$speed" && sudo -n "$NBFC_BIN" set -f 1 -s "$speed"
    fi
    sleep 0.5 && pkill -RTMIN+2 i3blocks
    notify-send -u low "❄️ Cooler Acer Nitro" "Perfil aplicado: $label"
}

case "$chosen" in
    "$opt_auto") set_fans "auto" "Automático" ;;
    "$opt_50")   set_fans 50 "50%" ;;
    "$opt_70")   set_fans 70 "70%" ;;
    "$opt_85")   set_fans 85 "85%" ;;
    "$opt_100")  set_fans 100 "100% (Máximo)" ;;
esac
