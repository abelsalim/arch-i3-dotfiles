#!/bin/bash

# Configurações de alerta e proteção (porcentagem)
HIBERNATE_LEVEL=5
CRITICAL=10
LOW=20
FULL=98

# Variáveis para armazenar o estado anterior
PREV_BAT=""
PREV_STATUS=""

while true; do
    # Lê o acpi apenas uma vez por ciclo
    ACPI_OUT=$(acpi -b)

    # Extrai a porcentagem (0 a 100)
    BAT=$(echo "$ACPI_OUT" | grep -P -o '[0-9]+(?=%)' | head -n 1)

    # Verifica o status atual (Charging, Discharging ou Full)
    if echo "$ACPI_OUT" | grep -q "Charging"; then
        STATUS="Charging"
    elif echo "$ACPI_OUT" | grep -q "Full"; then
        STATUS="Full"
    else
        STATUS="Discharging"
    fi

    # Se a porcentagem ou o status mudaram desde a última checagem:
    if [ "$BAT" != "$PREV_BAT" ] || [ "$STATUS" != "$PREV_STATUS" ]; then
        # 1. Atualiza o bloco de bateria no i3blocks via sinal RTMIN+1
        pkill -RTMIN+1 i3blocks

        # 2. Emite notificações e executa proteção apenas com mudança real de porcentagem
        if [ -n "$BAT" ] && [ "$BAT" != "$PREV_BAT" ]; then
            if [ "$STATUS" = "Discharging" ]; then
                if [ "$BAT" -le "$HIBERNATE_LEVEL" ]; then
                    notify-send -u critical "💤 Hibernando em 30s" "Bateria em $BAT%. Conecte o carregador para cancelar."
                    sleep 30
                    if acpi -b | grep -q "Discharging"; then
                        systemctl hibernate || systemctl suspend
                    fi
                elif [ "$BAT" -le "$CRITICAL" ]; then
                    notify-send -u critical "🔋 BATERIA CRÍTICA!" "Rápido, conecte o carregador! ($BAT%)"
                elif [ "$BAT" -le "$LOW" ]; then
                    notify-send -u normal "⚠️ Bateria Baixa" "Sua bateria está em $BAT%. Considere carregar."
                fi
            elif [ "$STATUS" = "Charging" ]; then
                if [ "$BAT" -ge "$FULL" ]; then
                    notify-send -u low "✅ Bateria Cheia" "A bateria atingiu $BAT%. Pode desconectar."
                fi
            fi
        fi

        # Atualiza o registro dos valores anteriores
        PREV_BAT="$BAT"
        PREV_STATUS="$STATUS"
    fi

    # Intervalo de verificação em segundos
    sleep 15
done
