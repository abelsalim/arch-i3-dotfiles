#!/bin/bash

# Pega a saída completa do acpi para evitar rodar o comando várias vezes
ACPI_OUT=$(acpi -b)

# Extrai a porcentagem (ex: 85)
BAT=$(echo "$ACPI_OUT" | grep -P -o '[0-9]+(?=%)')

# Se a bateria não for encontrada, sai silenciosamente
if [ -z "$BAT" ]; then
    echo "No BAT"
    exit 0
fi

# Verifica se está carregando (Charging) ou descarregando (Discharging)
if echo "$ACPI_OUT" | grep -q "Charging"; then
    STATUS="Charging"
    ICON="⚡" 
    COLOR="#00ff00" # Verde quando está carregando
elif echo "$ACPI_OUT" | grep -q "Full"; then
    STATUS="Full"
    ICON="🔌"
    COLOR="#00ff00" # Verde quando está cheia
else
    STATUS="Discharging"
    ICON="🔋"
    COLOR="#ffffff" # Branco/Cinza padrão
fi

# Sobrescreve a cor se a bateria estiver baixa E não estiver carregando
if [ "$STATUS" = "Discharging" ]; then
    if [ "$BAT" -le 5 ]; then
        COLOR="#ff0000" # Vermelho
        echo "BAT: $ICON $BAT%"
        echo "$COLOR"
        exit 33 # Estado URGENT para o i3blocks
    elif [ "$BAT" -le 20 ]; then
        COLOR="#FF8000" # Laranja
    fi
fi

# Imprime o ícone, a porcentagem e a cor
echo "BAT: $ICON $BAT%"
echo "$COLOR"

