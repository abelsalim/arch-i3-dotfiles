# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Evita entradas duplicadas no PATH ao recarregar o .zshrc (sz)
typeset -U path PATH

# Linguagem
export LANG=pt_BR.UTF-8
export LC_ALL=pt_BR.UTF-8

# Tema ZSH
ZSH_THEME="agnoster"
[[ -z "$SSH_CONNECTION" ]] && DEFAULT_USER="$USER"

# Plugins (zsh-syntax-highlighting deve ser sempre o último)
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# Importa as configurações modulares
for cfg in aliases functions odoo python; do
    [[ -f "$HOME/.zsh/config/${cfg}.zsh" ]] && source "$HOME/.zsh/config/${cfg}.zsh"
done

# Importa configurações do fzf (Arch Linux)
[[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh

# PATH
if [[ -d "$HOME/.lmstudio/bin" ]]; then path+=("$HOME/.lmstudio/bin"); fi
