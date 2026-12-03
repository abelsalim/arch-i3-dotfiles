# Inicia temporizador visual Pomodoro no terminal
# Uso: pomodoro [duração]
# Exemplo: pomodoro 25m  (padrão: 25m; aceita 50m, 1h30m, 90s)
# Dependência: termdown
pomodoro() {
    termdown "${1:-25m}" -b -c 5 -T "Pomodoro" -t "Descanso!"
}

# Remove recursivamente cache e bytecode Python (.pyc, .pyo, __pycache__)
# Uso: pyclean
# Detalhes: Ignora .git, .venv, venv e node_modules a partir do diretório atual.
pyclean() {
    find . \
        \( -name ".git" -o -name ".venv" -o -name "venv" -o -name "node_modules" \) -prune -o \
        \( -type d -name "__pycache__" -exec rm -rf {} + \) -o \
        \( -type f \( -name "*.py[co]" -o -name "*.py~" \) -delete \)
}

# Gerenciador interativo de dispositivos Bluetooth via fzf
# Uso: bt [scan | off]
# Atalhos no menu: Enter (Conectar/Parear) | Ctrl-S (Scan 6s) | Ctrl-R (Pareados) | Ctrl-T (Trust) | Ctrl-X (Remover)
# Exemplo: bt scan  (liga o adaptador e busca novos dispositivos por 6 segundos)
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

# Busca arquivos ocultos/projeto via ripgrep com preview (bat) e abre no Neovim
# Uso: vf
# Detalhes: Respeita .gitignore e ~/.rgignore; exibe as primeiras 200 linhas no painel lateral.
vf() {
    local file
    file=$(rg --files --hidden --glob '!.git/*' | \
        fzf --preview 'bat --style=numbers --color=always --line-range :200 {}') && nvim "$file"
}

# Inspeciona serviços do systemd com status colorido em tempo real no preview
# Uso: sys [--user]
# Exemplo: sys --user  (lista apenas serviços da sessão do usuário)
sys() {
    systemctl list-units --type=service --all --no-legend --plain "$@" | \
        awk '{print $1}' | \
        fzf --preview "SYSTEMD_COLORS=1 systemctl status $* {}"
}

# Abre shell interativo (bash ou sh) dentro de um container Docker ativo
# Uso: dsh
# Detalhes: Lista apenas containers em execução e conecta via 'docker exec -it'.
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

# Busca conteúdo de arquivos em tempo real (rg + fzf) e abre na linha exata no Neovim
# Uso: fif [termo inicial]
# Atalhos: Ctrl-D/U (rolar preview) | Enter (abrir arquivo no Neovim na linha destacada)
# Exemplo: fif def.*compute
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

# Encerra processos do usuário ordenados por consumo de CPU (suporta seleção múltipla)
# Uso: fkill [sinal]
# Atalhos: Tab (marcar múltiplos processos) | Enter (enviar sinal)
# Exemplo: fkill 9  (envia SIGKILL; padrão sem argumento: SIGTERM/15)
fkill() {
    local sig="${1:-15}"
    ps -u "$USER" -o pid,%cpu,%mem,args --sort=-%cpu | \
        fzf --header-lines=1 --multi --prompt="Kill (-$sig) > " | \
        awk '{print $1}' | xargs -r kill "-$sig"
}

# Catálogo interativo de funções customizadas do Zsh com ajuda detalhada no preview
# Uso: fn
# Atalhos: Enter (preenche comando no prompt para editar/executar) | Ctrl-D/U (rolar ajuda)
# Detalhes: Lê funções de ~/.zsh/config/functions.zsh e ~/.zsh/config/odoo.zsh.
fn() {
    local dir="$HOME/.zsh/config"
    local selected func

    selected=$(awk '
        /^# / {
            if (desc == "") desc = substr($0, 3)
            next
        }
        /^[a-zA-Z0-9_-]+\(\)[[:space:]]*\{/ {
            name = $1
            sub(/\(\).*/, "", name)
            printf "%-14s │ %s\n", name, (desc != "" ? desc : "Sem descrição")
            desc = ""
            next
        }
        !/^[[:space:]]*$/ { desc = "" }
    ' "$dir"/functions.zsh "$dir"/odoo.zsh 2>/dev/null | \
        fzf --height=55% --layout=reverse --border \
            --prompt="Funções Zsh > " \
            --header="Enter: Preencher comando no terminal | Ctrl-D/U: Rolar help" \
            --bind 'ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up' \
            --preview "awk -v target={1} '
                /^# / { comment = (comment == \"\" ? \$0 : comment \"\n\" \$0); next }
                \$0 ~ \"^\" target \"\\\\(\\\\)\\\\s*\\\\{\" {
                    if (comment != \"\") print comment
                    printing = 1
                }
                printing { print }
                printing && /^}/ { exit }
                !/^[[:space:]]*$/ && !printing { comment = \"\" }
            ' \"$dir\"/functions.zsh \"$dir\"/odoo.zsh | bat --style=plain --color=always --language=zsh" \
            --preview-window="right:60%:wrap")

    [[ -z "$selected" ]] && return
    func="${selected%% *}"
    print -z "$func "
}
