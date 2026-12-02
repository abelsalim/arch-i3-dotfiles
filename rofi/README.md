# Configuração do Rofi & Applet MPV

Configuração enxuta do **Rofi** baseada nos layouts de `adi1090x/rofi`, mantendo apenas os temas ativos (sem imagens binárias ou presets não utilizados) e o applet customizado de controle do **MPV**.

---

## Estrutura e Mapeamento

```text
rofi/                               ──► ~/.config/rofi
├── config.rasi                     # Configuração global (modos, fonte, terminal e tema padrão)
├── README.md                       # Documentação do módulo
├── colors/
│   └── onedark.rasi                # Paleta OneDark compartilhada
├── launchers/
│   └── type-1/
│       ├── style-1.rasi            # Tema principal (800px, 2 colunas, bordas arredondadas)
│       └── shared/                 # Imports de cores e fonte (JetBrains Mono Nerd Font 10)
└── applets/
    ├── bin/
    │   └── mpv.sh                  # Applet interativo de controle do MPV via playerctl
    ├── shared/                     # Cores, fonte e seleção de tema do applet (theme.bash)
    └── type-1/
        └── style-1.rasi            # Layout vertical compacto (400px, 1 coluna)
```

---

## Integração com o i3wm

Todos os menus abaixo herdam `config.rasi` (exceto o applet MPV, que usa `applets/type-1/style-1.rasi`):

| Atalho (`i3/config`) | Modo / Script | Função |
| :--- | :--- | :--- |
| `$mod + d` | `rofi -show drun` | Lançador de aplicativos (`drun`, `run`, `window`, `filebrowser`) |
| `$mod + c` | `rofi -show calc -modi calc` | Calculadora rápida |
| `$mod + Shift + v` | `greenclip print` | Histórico da área de transferência |
| `$mod + Shift + y` | `applets/bin/mpv.sh` | Controle de mídia do MPV (Play/Pause, Stop, Anterior/Próximo, Repeat e Shuffle) |

---

## Visual e Customização

* **Paleta ativa:** `colors/onedark.rasi` (`#1E2127` fundo, `#61AFEF` seleção, `#98C379` ativo, `#E06C75` urgente). Alterar esse arquivo atualiza simultaneamente o lançador principal e o applet MPV.
* **Fonte:** `JetBrains Mono Nerd Font` (`10pt` nos temas, `11pt` no `config.rasi`).

---

## Dependências

```bash
# Pacotes oficiais (Arch Linux)
sudo pacman -S rofi rofi-calc playerctl ttf-jetbrains-mono-nerd papirus-icon-theme

# Pacote AUR (histórico de clipboard)
yay -S rofi-greenclip
```