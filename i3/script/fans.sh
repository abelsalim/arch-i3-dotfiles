#!/usr/bin/env bash

# Clique esquerdo abre o applet Rofi de controle dos coolers
[[ "$BLOCK_BUTTON" == "1" ]] && ~/.config/rofi/applets/bin/fan.sh >/dev/null 2>&1 &

NBFC_BIN=$(command -v nbfc)
[[ -z "$NBFC_BIN" ]] && exit 0

"$NBFC_BIN" status -a 2>/dev/null | awk -F': ' '
    /^Auto Control Enabled/ {
        idx++
        auto[idx] = $2
    }
    /^Current Fan Speed/ {
        curr[idx] = int($2 + 0.5)
    }
    /^Target Fan Speed/ {
        targ[idx] = int($2 + 0.5)
    }
    END {
        if (idx >= 2) {
            s1 = (auto[1] == "False") ? targ[1] : curr[1]
            s2 = (auto[2] == "False") ? targ[2] : curr[2]
            printf "󰈐 %d%%/%d%%\n", s1, s2
            if (s1 >= 85 || s2 >= 85) print "\n#E0AF68"
        } else if (idx == 1) {
            s1 = (auto[1] == "False") ? targ[1] : curr[1]
            printf "󰈐 %d%%\n", s1
        }
    }
'
