# Odoo 19
venv_odoo_19="$HOME/code/odoo_19/.venv/bin/activate"
config_odoo_19="$HOME/code/odoo_19/conf/odoo_19.conf"
script_odoo_19="$HOME/code/odoo_19/odoo/odoo-bin"

# Encerra forçadamente processos residuais do servidor Odoo 19
# Uso: kill_odoo_19
# Detalhes: Busca por 'odoo-bin -c odoo_19.conf' e envia SIGKILL (-9) de forma silenciosa.
kill_odoo_19() {
    pkill -9 -f "$script_odoo_19 -c $config_odoo_19" 2>/dev/null || true
}

# Inicia o servidor web do Odoo 19 no ambiente virtual (.venv)
# Uso: sodoo_19 [flags extras do odoo-bin]
# Exemplo: sodoo_19 --dev=reload,qweb,xml
# Detalhes: Ativa o .venv, sobe o servidor e garante limpeza de processos ao encerrar (Ctrl+C).
sodoo_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" -c "$config_odoo_19" "$@"
    )
    kill_odoo_19
}

# Atualiza ou instala módulos do Odoo 19 sem subir servidor HTTP
# Uso: aodoo_19 -u <modulo> | -i <modulo> [-d <banco>]
# Exemplo: aodoo_19 -d odoo19_dev -u sale_management
# Detalhes: Executa com --stop-after-init --no-xmlrpc e encerra logo após aplicar as alterações.
aodoo_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" --stop-after-init --no-xmlrpc -c "$config_odoo_19" "$@"
    )
}

# Abre o console Python interativo conectado ao ORM do Odoo 19
# Uso: shell_19 [-d <banco>]
# Exemplo: shell_19 -d odoo19_dev
# Detalhes: Carrega o ambiente do Odoo sem HTTP (--no-xmlrpc), expondo 'env' e 'self'.
shell_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" shell --no-xmlrpc -c "$config_odoo_19" "$@"
    )
}
