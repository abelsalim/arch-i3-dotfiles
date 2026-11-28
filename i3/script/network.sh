#!/usr/bin/env bash

# Lê estado, tipo, dispositivo e nome da conexão em uma única chamada
# Ignora interfaces externas (como lo e docker0, cujo estado é "connected (externally)")
ACTIVE_INFO=$(nmcli -t -f STATE,TYPE,DEVICE,CONNECTION dev | awk -F: '
    $1 == "connected" && $2 != "loopback" && $2 != "bridge" {
        conn = substr($0, length($1) + length($2) + length($3) + 4)
        gsub(/\\:/, ":", conn)
        print $2 ":" $3 ":" conn
    }
')

# Interações com o mouse no i3blocks
case "$BLOCK_BUTTON" in
    1)
        # Clique esquerdo: abre o gerenciador de rede no terminal
        kitty -e nmtui >/dev/null 2>&1 &
        ;;
    3)
        # Clique direito: copia o IPv4 local da conexão principal
        PRIMARY_DEV=$(echo "$ACTIVE_INFO" | head -n 1 | cut -d: -f2)
        if [[ -n "$PRIMARY_DEV" ]]; then
            IP_ADDR=$(ip -4 -o addr show dev "$PRIMARY_DEV" | awk '{print $4}' | cut -d/ -f1 | head -n 1)
            if [[ -n "$IP_ADDR" ]]; then
                printf '%s' "$IP_ADDR" | xclip -selection clipboard
                notify-send -u low "🌐 Rede" "IP copiado: $IP_ADDR ($PRIMARY_DEV)"
            fi
        fi
        ;;
esac

# Sem conexão ativa
if [[ -z "$ACTIVE_INFO" ]]; then
    echo "❌ Disconnected"
    echo "#FF5555"
    exit 0
fi

# Prioriza cabo (ethernet) sobre Wi-Fi caso ambos estejam conectados
LINE=$(echo "$ACTIVE_INFO" | grep '^ethernet:' | head -n 1)
[[ -z "$LINE" ]] && LINE=$(echo "$ACTIVE_INFO" | grep '^wifi:' | head -n 1)
[[ -z "$LINE" ]] && LINE=$(echo "$ACTIVE_INFO" | head -n 1)

TYPE=$(echo "$LINE" | cut -d: -f1)
CONN=$(echo "$LINE" | cut -d: -f3-)

# Adiciona cadeado caso exista VPN ou WireGuard ativa em paralelo
VPN_TAG=""
echo "$ACTIVE_INFO" | grep -qE '^(vpn|wireguard):' && VPN_TAG=" 🔒"

if [[ "$TYPE" == "ethernet" ]]; then
    echo "🔌 Wired${VPN_TAG}"
elif [[ "$TYPE" == "wifi" ]]; then
    # Lê a força do sinal do cache sem disparar scan na placa Wi-Fi
    SIGNAL=$(nmcli -t -f ACTIVE,SIGNAL dev wifi list --rescan no 2>/dev/null | awk -F: '$1=="yes" {print $2; exit}')
    if [[ -n "$SIGNAL" ]]; then
        echo "🌐 ${CONN} (${SIGNAL}%)${VPN_TAG}"
    else
        echo "🌐 ${CONN}${VPN_TAG}"
    fi
else
    echo "🌐 ${CONN}${VPN_TAG}"
fi
