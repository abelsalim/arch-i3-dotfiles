# Pomodoro (padrão: 25m se chamado sem argumento)
pomodoro() {
    termdown "${1:-25m}" -b -c 5 -T "Pomodoro" -t "Descanso!"
}

# Remove bytecode Python ignorando .git, .venv e node_modules
pyclean() {
    find . \
        \( -name ".git" -o -name ".venv" -o -name "venv" -o -name "node_modules" \) -prune -o \
        \( -type d -name "__pycache__" -exec rm -rf {} + \) -o \
        \( -type f \( -name "*.py[co]" -o -name "*.py~" \) -delete \)
}

# Bluetooth interativo via fzf
bt() {
    if [[ "$1" == "off" ]]; then
        bluetoothctl devices Connected | awk '{print $2}' | xargs -r -n1 bluetoothctl disconnect
        return
    fi

    local devices prompt
    if [[ "$1" == "scan" ]]; then
        bluetoothctl power on >/dev/null
        echo "Escaneando dispositivos por 6s..."
        bluetoothctl --timeout 6 scan on >/dev/null
        devices=$(bluetoothctl devices | sed 's/^Device //')
        prompt="BT [Todos] > "
    else
        devices=$(bluetoothctl devices Paired | sed 's/^Device //')
        prompt="BT [Pareados] > "
    fi

    local out key selection mac name info
    out=("${(@f)$(printf '%s\n' "$devices" | \
        fzf --height=50% --layout=reverse --border \
            --prompt="$prompt" \
            --header="Enter: Conectar/Parear | Ctrl-S: Scan (6s) | Ctrl-R: Pareados | Ctrl-T: Trust | Ctrl-X: Remover" \
            --expect=ctrl-t,ctrl-x \
            --bind 'ctrl-s:execute(bluetoothctl power on >/dev/null; echo "Escaneando dispositivos por 6s..."; bluetoothctl --timeout 6 scan on >/dev/null)+reload(bluetoothctl devices | sed "s/^Device //")+change-prompt(BT [Todos] > )' \
            --bind 'ctrl-r:reload(bluetoothctl devices Paired | sed "s/^Device //")+change-prompt(BT [Pareados] > )' \
            --bind 'ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up' \
            --preview 'bluetoothctl info {1}')}")

    key="${out[1]}"
    selection="${out[2]}"
    [[ -z "$selection" ]] && return

    mac="${selection%% *}"
    name="${selection#* }"

    case "$key" in
        ctrl-x)
            echo "Removendo $name ($mac)..."
            bluetoothctl remove "$mac"
            ;;
        ctrl-t)
            echo "Autorizando reconexão automática para $name..."
            bluetoothctl trust "$mac"
            ;;
        *)
            info=$(bluetoothctl info "$mac")
            if [[ "$info" == *"Paired: no"* ]]; then
                echo "Pareando, confiando e conectando a $name..."
                bluetoothctl power on >/dev/null
                bluetoothctl pair "$mac" && bluetoothctl trust "$mac" && bluetoothctl connect "$mac"
            elif [[ "$info" == *"Connected: yes"* ]]; then
                echo "Desconectando de $name..."
                bluetoothctl disconnect "$mac"
            else
                echo "Conectando a $name..."
                bluetoothctl power on >/dev/null
                bluetoothctl connect "$mac"
            fi
            ;;
    esac
}

# Busca arquivos (respeitando .gitignore) com preview lateral e abre no Neovim
vf() {
    local file
    file=$(rg --files --hidden --glob '!.git/*' | \
        fzf --preview 'bat --style=numbers --color=always --line-range :200 {}') && nvim "$file"
}

# Inspeciona serviços systemd (usa --plain para não quebrar com serviços failed marcados com ●)
sys() {
    systemctl list-units --type=service --all --no-legend --plain "$@" | \
        awk '{print $1}' | \
        fzf --preview "SYSTEMD_COLORS=1 systemctl status $* {}"
}

# Abre shell interativo em container Docker em execução (prefere bash, fallback para sh)
dsh() {
    local list cid
    list=$(docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Image}}")
    if [[ $(wc -l <<< "$list") -le 1 ]]; then
        echo "Nenhum container em execução."
        return 1
    fi
    cid=$(printf '%s\n' "$list" | fzf --header-lines=1 --prompt="Docker > " | awk '{print $1}')
    [[ -n "$cid" ]] && docker exec -it "$cid" sh -c 'command -v bash >/dev/null && exec bash || exec sh'
}

# Busca conteúdo em tempo real (rg + fzf + bat) e abre na linha exata no Neovim
fif() {
    local match file line
    local rg_cmd="rg --line-number --no-heading --color=always --smart-case --hidden --glob '!.git/*'"

    match=$(fzf --ansi --disabled --delimiter : \
        --query "${*:-}" \
        --header="Digite para buscar (use termo1.*termo2 para sequência) | Ctrl-D/U: Rolar preview" \
        --bind "start:reload:[ -n {q} ] && $rg_cmd {q} || true" \
        --bind "change:reload:sleep 0.05; [ -n {q} ] && $rg_cmd {q} || true" \
        --bind 'ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up' \
        --preview 'bat --style=numbers --color=always --highlight-line {2} {1}' \
        --preview-window '+{2}/2')

    [[ -z "$match" ]] && return
    file="${match%%:*}"
    line=$(cut -d: -f2 <<< "$match")
    nvim "+${line}" "$file"
}

# Encerra processos do usuário (padrão: SIGTERM/15; use "fkill 9" para SIGKILL)
fkill() {
    local sig="${1:-15}"
    ps -u "$USER" -o pid,%cpu,%mem,args --sort=-%cpu | \
        fzf --header-lines=1 --multi --prompt="Kill (-$sig) > " | \
        awk '{print $1}' | xargs -r kill "-$sig"
}