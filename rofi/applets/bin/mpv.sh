#!/usr/bin/env bash
source "$HOME"/.config/rofi/applets/shared/theme.bash
theme="$type/$style"
PLAYER="mpv"

if ! playerctl -p $PLAYER status > /dev/null 2>&1; then
    prompt='Offline'
    mesg="MPV não está rodando"
    status="offline"
else
    artist=$(playerctl -p $PLAYER metadata xesam:artist)
    title=$(playerctl -p $PLAYER metadata xesam:title)
    status=$(playerctl -p $PLAYER status)
    prompt="${artist:-Sem Artista}"
    mesg="${title:-Sem Título} :: $status"
fi

if [[ ( "$theme" == *'type-1'* ) || ( "$theme" == *'type-3'* ) || ( "$theme" == *'type-5'* ) ]]; then
    list_col='1'; list_row='6'
elif [[ ( "$theme" == *'type-2'* ) || ( "$theme" == *'type-4'* ) ]]; then
    list_col='6'; list_row='1'
fi

layout=$(cat ${theme} | grep 'USE_ICON' | cut -d'=' -f2)
if [[ "$layout" == 'NO' ]]; then
    [[ ${status} == "Playing" ]] && option_1=" Pause" || option_1=" Play"
    option_2=" Stop"; option_3=" Previous"; option_4=" Next"; option_5=" Repeat"; option_6=" Random"
else
    [[ ${status} == "Playing" ]] && option_1="" || option_1=""
    option_2=""; option_3=""; option_4=""; option_5=""; option_6=""
fi

rofi_cmd() {
    rofi -theme-str "listview {columns: $list_col; lines: $list_row;}" \
        -theme-str 'textbox-prompt-colon {str: "";}' \
        -dmenu -p "$prompt" -mesg "$mesg" -markup-rows -theme ${theme}
}

chosen=$(echo -e "$option_1\n$option_2\n$option_3\n$option_4\n$option_5\n$option_6" | rofi_cmd)

case ${chosen} in
    $option_1) playerctl -p $PLAYER play-pause ;;
    $option_2) playerctl -p $PLAYER stop ;;
    $option_3) playerctl -p $PLAYER previous ;;
    $option_4) playerctl -p $PLAYER next ;;
    $option_5) playerctl -p $PLAYER loop ;;
    $option_6) playerctl -p $PLAYER shuffle ;;
esac
