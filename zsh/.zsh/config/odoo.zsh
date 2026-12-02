# Odoo 19
venv_odoo_19="$HOME/code/odoo_19/.venv/bin/activate"
config_odoo_19="$HOME/code/odoo_19/conf/odoo_19.conf"
script_odoo_19="$HOME/code/odoo_19/odoo/odoo-bin"

kill_odoo_19() {
    pkill -9 -f "$script_odoo_19 -c $config_odoo_19" 2>/dev/null || true
}

sodoo_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" -c "$config_odoo_19" "$@"
    )
    kill_odoo_19
}

aodoo_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" --stop-after-init --no-xmlrpc -c "$config_odoo_19" "$@"
    )
}

shell_19() {
    clear
    (
        source "$venv_odoo_19" &&
        "$script_odoo_19" shell --no-xmlrpc -c "$config_odoo_19" "$@"
    )
}