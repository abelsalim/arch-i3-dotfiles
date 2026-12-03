# Configuração do Rofi & Applets (MPV & Coolers)

Configuração enxuta do **Rofi** baseada nos layouts de `adi1090x/rofi`, mantendo apenas os temas ativos (sem imagens binárias ou presets não utilizados), paleta **Monokai Pro Classic** sincronizada com o restante do sistema e applets customizados de controle do **MPV** e das ventoinhas (**Acer Nitro / NBFC**).

---

## Estrutura e Mapeamento

```text
rofi/                               ──► ~/.config/rofi
├── config.rasi                     # Configuração global (modos, fonte, terminal e tema padrão)
├── README.md                       # Documentação do módulo
├── colors/
│   └── monokai.rasi                # Paleta Monokai Pro Classic compartilhada
├── launchers/
│   └── type-1/
│       ├── style-1.rasi            # Tema principal (800px, 2 colunas, bordas arredondadas)
│       └── shared/                 # Imports de cores e fonte (JetBrains Mono Nerd Font 10)
└── applets/
    ├── bin/
    │   ├── fan.sh                  # Applet interativo de controle dos coolers via nbfc
    │   └── mpv.sh                  # Applet interativo de controle do MPV via playerctl
    ├── shared/                     # Cores, fonte e seleção de tema dos applets (theme.bash)
    └── type-1/
        └── style-1.rasi            # Layout vertical compacto (400px, 1 coluna)
```

---

## Integração com o i3wm

Todos os menus abaixo herdam `config.rasi` (exceto os applets, que usam `applets/type-1/style-1.rasi`):

| Atalho (`i3/config`) | Modo / Script | Função |
| :--- | :--- | :--- |
| `$mod + d` | `rofi -show drun` | Lançador de aplicativos (`drun`, `run`, `window`, `filebrowser`) |
| `$mod + c` | `rofi -show calc -modi calc` | Calculadora rápida |
| `$mod + Shift + v` | `greenclip print` | Histórico da área de transferência |
| `$mod + Shift + y` | `applets/bin/mpv.sh` | Controle de mídia do MPV (Play/Pause, Stop, Anterior/Próximo, Repeat e Shuffle) |
| `XF86Launch3` (Tecla NitroSense) | `applets/bin/fan.sh` | Controle de rotação dos coolers CPU/GPU (`Automático`, `50%`, `70%`, `85%`, `100%`) |

---

## Visual e Customização

* **Paleta ativa:** `colors/monokai.rasi` (`#1E1E1E` fundo, `#272822` superfície secundária, `#FDFFF1` texto, `#F92672` seleção, `#A6E22E` ativo, `#FD971F` urgente). Alterar esse arquivo atualiza simultaneamente o lançador principal e os applets.
* **Fonte:** `JetBrains Mono Nerd Font` (`10pt` nos temas, `11pt` no `config.rasi`).

---

## Dependências

```bash
# Pacotes oficiais (Arch Linux)
sudo pacman -S rofi rofi-calc playerctl libnotify ttf-jetbrains-mono-nerd papirus-icon-theme

# Pacotes AUR (histórico de clipboard e controle de coolers Acer Nitro)
yay -S rofi-greenclip nbfc-linux
```