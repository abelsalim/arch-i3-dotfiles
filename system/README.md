# Sistema, X11, Notificações & Utilitários (`system/`)

Configurações complementares de sessão gráfica (**X11 / xinit**), daemon de notificações (**Dunst**), histórico de clipboard (**Greenclip**), **Git**, **VS Code**, **htop** e papel de parede.

---

## Estrutura e Mapeamento

| Origem no Repositório | Destino no Sistema | Modo | Função |
| :--- | :--- | :--- | :--- |
| `system/.xinitrc` | `~/.xinitrc` | Symlink | Inicializa layout `setxkbmap br`, propaga ambiente D-Bus (`systemd --user`) e executa `exec i3` |
| `system/.gitconfig` | `~/.gitconfig` | Symlink | Identidade Git (`abelsalim`), branch padrão `main` e editor `nvim` |
| `system/greenclip.toml` | `~/.config/greenclip.toml` | Symlink | Histórico de clipboard com suporte a imagens (`max_history_length = 50`) |
| `system/dunst/dunstrc` | `~/.config/dunst/dunstrc` | Symlink | Notificações arredondadas (`radius = 10`) na paleta `#16161E` / `#345e81` |
| `system/wallpaper/1.png` | `~/Pictures/wallpaper/1.png` | Symlink | Papel de parede carregado pelo `feh` no `i3/config` |
| `system/vscode/` | `~/.config/Code/User/` | Symlink | `settings.json`, `keybindings.json` e lista `extensions.txt` |
| `system/htop/htoprc` | `~/.config/htop/htoprc` | Cópia | Layout inicial de colunas/medidores (copiado sem symlink pois o `htop` reescreve o arquivo ao sair) |

---

## Restaurar Extensões do VS Code

```bash
xargs -n 1 code --install-extension < ~/code/arch-i3-dotfiles/system/vscode/extensions.txt
```
