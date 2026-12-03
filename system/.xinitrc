#!/bin/sh

userresources=$HOME/.Xresources
usermodmap=$HOME/.Xmodmap
sysresources=/etc/X11/xinit/.Xresources
sysmodmap=/etc/X11/xinit/.Xmodmap

[ -f "$sysresources" ] && xrdb -merge "$sysresources"
[ -f "$sysmodmap" ] && xmodmap "$sysmodmap"
[ -f "$userresources" ] && xrdb -merge "$userresources"
[ -f "$usermodmap" ] && xmodmap "$usermodmap"

# Layout de teclado ABNT2
setxkbmap br

# Propaga DISPLAY e XAUTHORITY para o systemd --user (portais XDG, dunst, etc.)
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY

exec i3
