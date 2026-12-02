# Configuração do Zsh, Ripgrep & Utilitários CLI

Configuração modular do **Zsh** com **Oh My Zsh**, exclusões globais do **ripgrep** (`.rgignore`), funções interativas baseadas em `fzf`/`rg`/`bat` e wrappers de desenvolvimento Python e Odoo 19.

---

## Estrutura e Mapeamento de Symlinks

```text
zsh/
├── .rgignore               ──► ~/.rgignore
├── .zshrc                  ──► ~/.zshrc
├── README.md               (documentação do módulo)
└── .zsh/                   ──► ~/.zsh
    └── config/             (carregado via ~/.zsh/config/*.zsh)
        ├── aliases.zsh     # Aliases rápidos de shell e manuais
        ├── functions.zsh   # Ferramentas interativas (fzf, Bluetooth, Docker, systemd, ripgrep)
        ├── odoo.zsh        # Wrappers de execução e shell do Odoo 19
        └── python.zsh      # Variáveis de debug e bytecode Python
```

---

## 1. Base, Tema, Plugins e Ripgrep (`.zshrc` e `.rgignore`)

* **Framework:** Oh My Zsh (`~/.oh-my-zsh`)
* **Tema:** `agnoster` (com `DEFAULT_USER="$USER"` para ocultar `user@host` em sessões locais)
* **Locale:** `pt_BR.UTF-8` (`LANG` e `LC_ALL` — requer `pt_BR.UTF-8` habilitado em `/etc/locale.gen`)
* **Plugins:** `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting` *(carregado por último)*
* **Integrações:** Keybindings e autocompletar do `fzf` (`/usr/share/fzf/{key-bindings,completion}.zsh`) e binários locais em `$HOME/.lmstudio/bin`
* **Exclusões globais do Ripgrep (`~/.rgignore`):** Ignora `.cache/`, `.local/`, `.mozilla/` e `.npm/` em buscas com `rg --hidden`, mantendo `fif`, `vf` e buscas no Neovim rápidas a partir da `~`.

---

## 2. Aliases (`~/.zsh/config/aliases.zsh`)

| Alias | Comando | Observação |
| :--- | :--- | :--- |
| `nz` | `nvim ~/.zshrc` | Abre o ponto de entrada do Zsh no Neovim |
| `sz` | `source ~/.zshrc` | Recarrega as configurações na sessão atual (para recarga limpa removendo funções antigas da memória, use `exec zsh`) |
| `man` | `man -L pt_BR` | Prioriza páginas de manual em português com fallback automático para inglês |

---

## 3. Funções Interativas e Utilitários (`~/.zsh/config/functions.zsh`)

| Comando | Ação | Dependências |
| :--- | :--- | :--- |
| **`fif [termo]`** | Busca conteúdo em tempo real (`rg --hidden`, ignorando `.git/`) com preview destacado (`bat`) e abre o Neovim na linha exata. | `ripgrep`, `fzf`, `bat`, `neovim` |
| **`vf`** | Seleciona arquivos com preview lateral das primeiras 200 linhas (`bat`) e abre no Neovim. | `fzf`, `bat`, `neovim` |
| **`bt [scan\|off]`** | Gerenciador Bluetooth via `fzf`. `bt` lista pareados; `bt scan` faz varredura de 6s; `bt off` desconecta dispositivos ativos. **Atalhos:** `Enter` (parear/conectar/desconectar), `Ctrl-S` (scan), `Ctrl-R` (pareados), `Ctrl-T` (trust), `Ctrl-X` (remover), `Ctrl-D/U` (rolar preview). | `bluez-utils`, `fzf` |
| **`sys`** | Lista unidades `systemd` com `systemctl status` em tempo real no painel lateral. | `systemd`, `fzf` |
| **`dsh`** | Seleciona container Docker em execução via `fzf` e abre um shell interativo dentro dele. | `docker`, `fzf` |
| **`fkill`** | Lista processos do usuário ordenados por uso de CPU (`Tab` para seleção múltipla) e encerra os selecionados. | `fzf` |
| **`pomodoro <tempo>`** | Temporizador visual no terminal (ex: `pomodoro 25m`). | `termdown` *(AUR / pipx)* |
| **`pyclean`** | Remove recursivamente bytecode Python (`.pyc`, `.pyo`, `.py~` e `__pycache__`) a partir do diretório atual. | `find` |

---

## 4. Python & Odoo 19 (`~/.zsh/config/python.zsh` e `odoo.zsh`)

* **Python (`python.zsh`):**
  * `PYTHONBREAKPOINT=ipdb.set_trace` — Usa `ipdb` ao chamar `breakpoint()`. **Atenção:** em ambientes virtuais sem `ipdb` instalado, o Python ignora `breakpoint()` com um `RuntimeWarning`; instale `ipdb` ou rode com `PYTHONBREAKPOINT=pdb.set_trace`.
  * `PYTHONDONTWRITEBYTECODE=True` — Impede a geração de arquivos `.pyc`.
* **Odoo 19 (`odoo.zsh`):** Aponta para `~/code/odoo_19` (`.venv`, `conf/odoo_19.conf` e `odoo/odoo-bin`):
  * `sodoo_19 [args]` — Ativa o `.venv`, inicia o servidor Odoo e garante a limpeza de processos residuais ao encerrar.
  * `aodoo_19 [args]` — Executa em modo `--stop-after-init --no-xmlrpc` (ex: `aodoo_19 -u meu_modulo`).
  * `shell_19` — Abre o shell interativo do Odoo (`odoo-bin shell --no-xmlrpc`).
  * `kill_odoo_19` — Encerra forçadamente processos residuais do Odoo 19.

---

## 5. Dependências em Instalação Limpa

```bash
# Pacotes oficiais (Arch Linux)
sudo pacman -S zsh fzf ripgrep bat bluez-utils docker neovim

# Pomodoro (via pipx ou AUR)
pipx install termdown

# Plugins externos do Oh My Zsh
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```