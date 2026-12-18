# Configuração do Ambiente i3wm & i3blocks

Documentação técnica da estrutura principal do gerenciador de janelas **i3wm** e da barra de status **i3blocks** armazenados em `~/.config/i3/`, detalhando atalhos, serviços de inicialização, regras de janelas, blocos de telemetria e configurações específicas de hardware.

---

## Estrutura de Diretórios

```text
~/.config/i3/
├── config           # Configuração principal do i3wm (atalhos, autostart, layout e bar)
├── i3blocks.conf    # Definição dos módulos, intervalos e sinais da barra superior
├── README.md        # Esta documentação geral do ambiente
└── script/          # Scripts auxiliares e daemons (ver script/README.md)
    ├── battery_notifier.sh
    ├── battery.sh
    ├── bluetooth_bar.sh
    ├── fans.sh
    ├── network.sh
    ├── README.md
    ├── scratchpad.sh
    └── weather.sh
```

---

## Índice

1. [`config` — Gerenciador de Janelas i3wm](#1-config--gerenciador-de-janelas-i3wm)
   * [Variáveis e Autostart](#variáveis-e-autostart)
   * [Aparência e Regras de Janelas](#aparência-e-regras-de-janelas)
   * [Mapa de Atalhos (Keybindings)](#mapa-de-atalhos-keybindings)
2. [`i3blocks.conf` — Barra de Status](#2-i3blocksconf--barra-de-status)
   * [Blocos Contextuais (Dinâmicos)](#blocos-contextuais-dinâmicos)
   * [Blocos de Hardware, Telemetria e Clima](#blocos-de-hardware-telemetria-e-clima)
3. [Manutenção e Recarregamento](#3-manutenção-e-recarregamento)
4. [Setup Específico de Máquina — Acer Nitro AN515-54](#4-setup-específico-de-máquina--acer-nitro-an515-54)
5. [Hibernação Automática (Configuração de Sistema)](#5-hibernação-automática-configuração-de-sistema)

---

## 1. `config` — Gerenciador de Janelas i3wm

* **Localização:** `~/.config/i3/config`
* **Dependências principais:** `i3-wm`, `i3blocks`, `i3lock`, `kitty`, `rofi`, `picom`, `feh`, `dunst`, `greenclip`, `xss-lock`, `dex`, `maim`, `xclip`, `playerctl`, `pactl`, `brightnessctl`, `nbfc-linux` (AUR)

### Variáveis e Autostart

* **Tecla Modificadora (`$mod`):** `Mod4` (Tecla Super / Windows).
* **Terminal Padrão (`$term`):** `kitty`.
* **Sinal de Atualização (`$refresh_blocks`):** `pkill -RTMIN+1 i3blocks` (usado para atualizar brilho e volume instantaneamente sem polling contínuo).
* **Serviços Iniciados no Boot (`exec`):**
  * `dex`: Executa entradas `.desktop` padrão do XDG.
  * `xss-lock` + `i3lock`: Bloqueio automático de tela antes de suspender o sistema.
  * `greenclip daemon`: Histórico da área de transferência.
  * `dunst`: Daemon de notificações.
  * `kitty --class scratchpad`: Terminal dedicado oculto em segundo plano para uso sob demanda.
* **Serviços Reiniciados no Reload (`exec_always`):**
  * `feh`: Define o papel de parede (`~/Pictures/wallpaper/1.png`).
  * `picom`: Reinicia o compositor de transparência e sombras de forma limpa.
  * `battery_notifier.sh`: Garante instância única do vigia de bateria em segundo plano.

### Aparência e Regras de Janelas

* **Bordas e Espaçamentos:** Bordas limpas de `2px` (`default_border pixel 2`) sem barra de título e `gaps inner/outer` de `5px`.
* **Paleta de Bordas:** Foco ativo em branco puro (`#FFFFFF`), inativo em cinza escuro (`#333333`) e urgente em vermelho (`#FF0000`).
* **Regras Específicas (`for_window`):**
  * `rofi`: Remove bordas (`border pixel 0`).
  * `Yazi: .*`: Abre em modo flutuante automaticamente.
  * Janelas flutuantes gerais (exceto `rofi`): Redimensiona para `80% × 85%` da tela (`80 ppt 85 ppt`) e centraliza.
  * `scratchpad`: Abre em modo flutuante com `80% × 85%` da tela (`80 ppt 85 ppt`), centralizado e enviado para o scratchpad.

### Mapa de Atalhos (Keybindings)

#### Sessão, Scratchpad e Gerenciamento de Janelas

| Atalho | Ação |
| :--- | :--- |
| `$mod + Shift + q` | Fecha a janela em foco (`kill`) |
| `$mod + Shift + c` | Recarrega o arquivo de configuração (`reload`) |
| `$mod + Shift + r` | Reinicia o i3 no local (`restart`) |
| `$mod + Shift + e` | Exibe confirmação para encerrar a sessão (`i3-nagbar`) |
| `$mod + j / k / l / ç` | Move o foco (Esquerda / Baixo / Cima / Direita — layout PT-PT) |
| `$mod + Shift + j / k / l / ç` | Move a janela na direção correspondente |
| `$mod + h` / `$mod + v` | Divide o container na horizontal / vertical |
| `$mod + f` | Alterna modo tela cheia (`fullscreen`) |
| `$mod + s / w / e` | Alterna layout: `stacking` / `tabbed` / `toggle split` |
| `$mod + Shift + -` | Redimensiona a janela em foco para `80% × 85%` centralizada e envia para o scratchpad |
| `$mod + -` | Alterna ciclicamente entre as janelas ocultas no scratchpad (`80% × 85%` centralizada) |
| `$mod + +` | Alterna exclusivamente o terminal dedicado `kitty -1 --class scratchpad` (`script/scratchpad.sh`) |
| `$mod + Shift + Space` | Alterna janela entre flutuante (`80% × 85%` centralizada, igual ao scratchpad) e lado a lado (`tiling`) |
| `$mod + Space` | Alterna o foco entre a camada flutuante e a camada lado a lado |
| `$mod + r` | Entra no modo de redimensionamento (`resize` com `j/k/l/ç` ou setas) |
| `$mod + 1..0` | Alterna para o workspace `1` a `10` (`$mod + Shift + 1..0` move a janela) |

#### Aplicativos, Rofi, Mídia e Capturas

| Atalho | Ação |
| :--- | :--- |
| `$mod + Return` | Abre o terminal (`kitty -1`) |
| `$mod + Shift + b` | Abre o navegador (`firefox`) |
| `$mod + Shift + p` | Abre o gerenciador de arquivos `yazi` no terminal |
| `$mod + Shift + s` | Abre o editor (`code`) |
| `$mod + d` | Lançador de aplicativos (`rofi -show drun`) |
| `$mod + Shift + v` | Histórico do clipboard (`rofi` + `greenclip`) |
| `$mod + c` | Calculadora rápida (`rofi -show calc`) |
| `XF86Launch3` (Tecla NitroSense) | Abre o applet Rofi de controle dos coolers (`~/.config/rofi/applets/bin/fan.sh`) |
| `$mod + y` | Toca playlist do YouTube Music em modo áudio aleatório via `mpv` |
| `$mod + Shift + y` | Alterna para o workspace 9 e abre/foca o YouTube Music PWA (`ytmusic.sh`) |
| `$mod + Shift + w` | Alterna para o workspace 8 e abre/foca o WhatsApp Web PWA (`whatsapp.sh`) |
| `$mod + p` / `.` / `,` | Play-Pause / Próxima / Anterior via `playerctl` |
| `Print` | Seleciona área da tela e copia para o clipboard (`maim` + `xclip`) |
| `Shift + Print` | Seleciona área da tela e salva em `~/Pictures/print_YYYYMMDD_HHMMSS.png` |
| `XF86Audio*` / `XF86MonBrightness*` | Ajusta volume (`±10%`), mudo e brilho (`±5%`) com atualização imediata na barra |

---

## 2. `i3blocks.conf` — Barra de Status

* **Localização:** `~/.config/i3/i3blocks.conf`
* **Configuração Global:** Separadores ativos (`separator=true`), largura de `11px` entre blocos e suporte a formatação Pango (`markup=pango`).
* **Fonte da Barra:** `JetBrains Mono, Noto Color Emoji 11` (fundo `#16161E`).

### Blocos Contextuais (Dinâmicos)

Estes blocos permanecem ocultos na barra quando inativos para evitar ruído visual:

* **`[music]` (`interval=3`):** Exibe artista e título truncados via `playerctl` (`🎵 Artista - Título`) apenas quando há mídia em reprodução.
* **`[capslock]` (`interval=2`):** Exibe o alerta destacado `CAPS` (`#E0AF68`) apenas quando o Caps Lock está ativado.
* **`[containers]` (`interval=15`):** Consulta `docker ps -q` e exibe `🐳 <qtd>` apenas quando há containers ativos em execução.

### Blocos de Hardware, Telemetria e Clima

| Bloco | Atualização | Funcionamento e Interações |
| :--- | :--- | :--- |
| **`[bright]`** | `once` + `signal=1` | Lê o percentual de brilho via `brightnessctl -m`. |
| **`[bluetooth]`** | `interval=15` | Executa `script/bluetooth_bar.sh` para exibir estado do Bluetooth e bateria do dispositivo conectado. |
| **`[volume]`** | `once` + `signal=1` | Lê o volume do sink padrão (`pactl`) ou exibe `MUTE`. **Clique esquerdo:** abre `pavucontrol`; **Clique direito:** alterna mudo. |
| **`[battery]`** | `interval=60` + `signal=1` | Executa `script/battery.sh` (integrado ao `battery_notifier.sh` e regra `udev`). |
| **`[network]`** | `interval=10` | Executa `script/network.sh` para exibir SSID/sinal Wi-Fi, `Wired`, VPN (`🔒`) ou `Disconnected`. |
| **`[temp]`** | `interval=10` | Lê a temperatura da CPU via `sensors` (`Package id 0` / `Tctl` / `Core 0` / `temp1`), destacando em vermelho (`#FF5555`) a partir de `80°C`. |
| **`[fans]`** | `interval=10` + `signal=2` | Executa `script/fans.sh` para exibir o percentual atual dos coolers CPU/GPU via `nbfc` (`󰈐 CPU%/GPU%`, destaque em `#E0AF68` acima de `85%`). **Clique esquerdo:** abre `fan.sh`. |
| **`[cpu_usage]`** | `interval=5` | Calcula o percentual de uso de CPU diretamente de `/proc/stat`. |
| **`[memory]`** | `interval=5` | Exibe RAM usada em GB e percentual via `free -m` (alerta vermelho acima de `80%`). **Clique esquerdo:** abre `htop` no `kitty`. |
| **`[disk]`** | `interval=300` | Mostra espaço usado e percentual da partição raiz `/` (`󰋊`) via `df -h`. |
| **`[weather]`** | `interval=900` | Executa `script/weather.sh` para exibir ícone e temperatura atual de Torres Vedras (Open-Meteo). |
| **`[time]`** | `interval=15` | Exibe dia da semana abreviado em português, data e hora (`LC_TIME=pt_PT.UTF-8`). |

---

## 3. Manutenção e Recarregamento

Para aplicar alterações feitas em qualquer arquivo desta pasta:

```bash
# Validar a sintaxe do i3 antes de recarregar
i3 -C

# Testar um bloco específico do i3blocks isoladamente no terminal
i3blocks -c ~/.config/i3/i3blocks.conf -o memory
```

* **Recarregar apenas o `config` sem reiniciar a barra:** `$mod + Shift + c`
* **Reiniciar completamente o `i3` e o `i3blocks`:** `$mod + Shift + r`
* **Documentação detalhada dos scripts internos:** Consulte [`script/README.md`](./script/README.md).

---

## 4. Setup Específico de Máquina — Acer Nitro AN515-54

Passos fora dos dotfiles (`/etc` e serviços do sistema) necessários para reativar o controle dos coolers (`Fan #0` CPU e `Fan #1` GPU) e a tecla física dedicada **NitroSense ("N")** após uma instalação limpa do Arch Linux neste notebook:

1. **Instalar e ativar o controlador NBFC (`nbfc-linux` via AUR):**

   ```bash
   yay -S nbfc-linux
   sudo nbfc update
   sudo nbfc config -a "Acer Nitro AN515-54"
   sudo systemctl enable --now nbfc_service
   ```

2. **Aguardar o sensor térmico `coretemp` antes de iniciar o `nbfc_service` (evita falso `[FAILED]` no boot):**

   ```bash
   sudo mkdir -p /etc/systemd/system/nbfc_service.service.d
   sudo tee /etc/systemd/system/nbfc_service.service.d/wait-coretemp.conf > /dev/null << 'EOF'
   [Unit]
   After=systemd-modules-load.service

   [Service]
   ExecStartPre=/usr/bin/bash -c 'modprobe -q coretemp; for i in {1..30}; do grep -ql "coretemp" /sys/class/hwmon/*/name 2>/dev/null && exit 0; sleep 0.1; done'
   EOF
   sudo systemctl daemon-reload
   ```

3. **Liberar `nbfc set` sem senha no `sudoers` (para o applet Rofi):**

   ```bash
   echo "$USER ALL=(root) NOPASSWD: $(command -v nbfc) set *" | sudo tee /etc/sudoers.d/nbfc-fan > /dev/null
   sudo chmod 0440 /etc/sudoers.d/nbfc-fan
   sudo visudo -cf /etc/sudoers.d/nbfc-fan
   ```

4. **Remapear o scancode `0xf5` da tecla NitroSense para `prog3` (`XF86Launch3` no X11):**

   *(No AN515-54, a tecla "N" envia `MSC_SCAN f5` / `KEY_PRESENTATION` código evdev `425`, invisível para o X11 até ser remapeada pelo `hwdb`)*

   ```bash
   sudo tee /etc/udev/hwdb.d/90-acer-nitrosense.hwdb > /dev/null << 'EOF'
   evdev:name:AT Translated Set 2 keyboard:*
    KEYBOARD_KEY_f5=prog3
   EOF

   sudo systemd-hwdb update && sudo udevadm trigger --subsystem-match=input
   ```

5. **Validar o mapeamento e o serviço após aplicar:**

   ```bash
   xmodmap -pke | grep -w 210 && nbfc status -a && i3-msg reload
   ```

   *(Saída esperada: `keycode 210 = XF86Launch3 NoSymbol XF86Launch3` e leitura ativa das temperaturas/ventoinhas).*

---

## 5. Hibernação Automática (Configuração de Sistema)

O script `script/battery_notifier.sh` aciona `systemctl hibernate` automaticamente quando a bateria atinge **`<= 5%`** em descarga (após aviso crítico de 30 segundos para cancelar ao conectar o carregador). Para que a hibernação em disco funcione no Arch Linux, é necessário configurar o `swapfile` e os parâmetros de retomada no bootloader fora deste repositório.

> **Atenção antes de replicar em outra máquina:**
> - **Nunca copie `UUID` ou `resume_offset` de outro computador:** esses valores são únicos por partição e por alocação física do arquivo. Sempre calcule na própria máquina; se apagar e recriar o `/swapfile`, o `resume_offset` muda e precisa ser atualizado no bootloader.
> - **Tamanho do `/swapfile`:** crie um arquivo com tamanho **igual ou superior à memória RAM instalada** (ex.: `16 GiB` para sistemas com `16 GiB` de RAM) para evitar falhas ao hibernar com aplicações pesadas abertas.
> - **Sistema de arquivos (`ext4` vs `btrfs`):** identifique o filesystem da raiz antes de criar o swap (`findmnt -no FSTYPE /`) e execute **apenas** o bloco correspondente ao seu formato.
> - **Initramfs (`mkinitcpio`):** o `/etc/mkinitcpio.conf` precisa conter o hook `systemd` (suporte nativo a retomada) ou o hook `resume` em `HOOKS=(...)`.
> - **Dual-boot:** evite montar partições em comum entre sistemas operacionais enquanto o Arch estiver hibernado (ou mantenha os sistemas em discos isolados) para prevenir corrupção de dados.
> - **Fallback seguro:** caso a hibernação não esteja habilitada no kernel, o `battery_notifier.sh` recorre automaticamente a `systemctl suspend`.

### Passo a passo para habilitar em uma nova máquina

1. **Verificar filesystem, swap atual, `mkinitcpio` e bootloader:**

   ```bash
   findmnt -no FSTYPE,UUID,AVAIL /
   swapon --show && free -h
   grep '^HOOKS=' /etc/mkinitcpio.conf
   ls -d /etc/default/grub /boot/loader/entries 2>/dev/null
   ```

2. **Criar o `/swapfile` (ajuste `16384` / `16g` conforme sua RAM) e calcular `resume` + `resume_offset`:**

   **Para `ext4`:**
   ```bash
   sudo swapoff /swapfile 2>/dev/null || true
   sudo dd if=/dev/zero of=/swapfile bs=1M count=16384 status=progress
   sudo chmod 0600 /swapfile
   sudo mkswap /swapfile
   sudo swapon /swapfile

   echo "resume=UUID=$(findmnt -no UUID -T /swapfile) resume_offset=$(sudo filefrag -v /swapfile | awk '$1=="0:" {gsub(/\.\./,"",$4); print $4}')"
   ```

   **Para `btrfs`:**
   ```bash
   sudo swapoff /swapfile 2>/dev/null || true
   sudo rm -f /swapfile
   sudo btrfs filesystem mkswapfile --size 16g --uuid clear /swapfile
   sudo swapon /swapfile

   echo "resume=UUID=$(findmnt -no UUID -T /swapfile) resume_offset=$(sudo btrfs inspect-internal map-swapfile -r /swapfile)"
   ```

   Confirme que o `/etc/fstab` monta o arquivo pelo caminho (adicione se não existir):
   ```text
   /swapfile none swap defaults 0 0
   ```

3. **Aplicar os parâmetros calculados no bootloader:**

   - **GRUB (`/etc/default/grub`):** adicione `resume=UUID=<SEU_UUID> resume_offset=<SEU_OFFSET>` em `GRUB_CMDLINE_LINUX_DEFAULT`, salve e regenere:
     ```bash
     sudo grub-mkconfig -o /boot/grub/grub.cfg
     ```
   - **systemd-boot (`/boot/loader/entries/*.conf`):** adicione `resume=UUID=<SEU_UUID> resume_offset=<SEU_OFFSET>` ao final da linha `options` da entrada principal.

4. **Reiniciar e validar:**

   ```bash
   # Após o reboot, confirme que ambos os parâmetros foram carregados pelo kernel
   grep -oE 'resume[^ ]*' /proc/cmdline && swapon --show

   # Teste manual de hibernação (salve arquivos abertos antes)
   systemctl hibernate
   ```
