# Scripts de Automação e Módulos — i3blocks & Sistema

Documentação técnica detalhada dos scripts auxiliares armazenados em `~/.config/i3/script/` e suas integrações com o sistema (`udev`, `dunst`, `nmcli`, `bluetoothctl`, `acpi`, `curl`, `python3`).

---

## Índice de Scripts

1. [`battery_notifier.sh`](#1-battery_notifiersh) — Vigia em segundo plano e alertas de bateria
2. [`battery.sh`](#2-batterysh) — Formatação visual da bateria no `i3blocks` e integração `udev`
3. [`bluetooth_bar.sh`](#3-bluetooth_barsh) — Status e bateria de dispositivos Bluetooth
4. [`fans.sh`](#4-fanssh) — Rotação atual dos coolers CPU/GPU (Acer Nitro / NBFC)
5. [`network.sh`](#5-networksh) — Status de conectividade, sinal Wi-Fi e ações de rede
6. [`weather.sh`](#6-weathersh) — Clima e temperatura local (Torres Vedras)
7. [`ytmusic.sh`](#7-ytmusicsh) — Lançamento/foco do YouTube Music PWA (workspace 9)
8. [`whatsapp.sh`](#8-whatsappsh) — Lançamento/foco do WhatsApp Web PWA (workspace 8)
9. [`scratchpad.sh`](#9-scratchpadsh) — Alternância e lançamento sob demanda do terminal scratchpad

---

## 1. `battery_notifier.sh`
* **Status:** Revisado e ativo
* **Execução:** Daemon em segundo plano iniciado pelo `i3` (`exec_always --no-startup-id`)
* **Dependências:** `acpi`, `libnotify` (`notify-send`), `dunst`, `procps-ng` (`pkill`)

### Funcionamento
Monitora o nível e o estado de carga da bateria em ciclos de **15 segundos**:
* Armazena o estado anterior (`PREV_BAT` e `PREV_STATUS`) para evitar processamento redundante.
* Dispara `pkill -RTMIN+1 i3blocks` sempre que a porcentagem ou o status de carregamento muda.
* Emite notificações via `notify-send` apenas quando há mudança real de porcentagem (evitando alertas repetidos ao plugar/desplugar o carregador):
  * **Hibernação automática (`<= 5%` descarregando):** Emite alerta crítico com 30s para conectar o carregador; permanecendo em `Discharging`, executa `systemctl hibernate` (com fallback para `systemctl suspend`).
  * **Crítico (`<= 10%` descarregando):** Urgência `critical`.
  * **Baixo (`<= 20%` descarregando):** Urgência `normal`.
  * **Cheio (`>= 98%` carregando):** Urgência `low`.

---

## 2. `battery.sh`
* **Status:** Revisado e ativo
* **Execução:** Sob demanda pelo `i3blocks` (`signal=1` / fallback `interval=60`)
* **Dependências:** `acpi`, `noto-fonts-emoji`

### Funcionamento
Lê a saída de `acpi -b` e retorna duas linhas para o `i3blocks` (texto e código hexadecimal de cor):
* **Carregando (`Charging`):** Ícone `⚡` | Cor `#00ff00` (Verde)
* **Cheia (`Full`):** Ícone `🔌` | Cor `#00ff00` (Verde)
* **Descarregando (`Discharging`):** Ícone `🔋` | Cor `#ffffff` (Branco), mudando para `#FF8000` (Laranja) em `<= 20%` e `#ff0000` (Vermelho + `exit 33` urgente) em `<= 5%`.

### Integração de Hardware (`udev`)
Para atualização no exato milissegundo em que o carregador é conectado ou desconectado, o sistema utiliza a regra `/etc/udev/rules.d/99-battery.rules`:

```udev
SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="*", ACTION=="change", RUN+="/usr/bin/pkill -RTMIN+1 i3blocks"
```

* **`SUBSYSTEM=="power_supply"`:** Filtra apenas eventos de bateria e adaptador AC.
* **`ENV{POWER_SUPPLY_ONLINE}=="*"`:** Dispara exclusivamente quando o cabo de energia é conectado ou desconectado, ignorando oscilações de voltagem ou temperatura da bateria.
* **`RUN+="/usr/bin/pkill ..."`:** Executa diretamente o binário do sistema para enviar o sinal `RTMIN+1` ao `i3blocks` da sessão ativa, sem invocar scripts da `/home` com privilégios de `root`.

#### Como ativar / recarregar a regra do `udev`
Sempre que criar ou editar `/etc/udev/rules.d/99-battery.rules`, execute os comandos abaixo no terminal para aplicar as alterações sem reiniciar o computador:

```bash
# 1. Recarrega os arquivos de regras do disco para a memória do udev
sudo udevadm control --reload-rules

# 2. Dispara o evento manualmente apenas para o subsistema de energia
sudo udevadm trigger --subsystem-match=power_supply
```

---

## 3. `bluetooth_bar.sh`
* **Status:** Revisado e ativo
* **Execução:** Periódica pelo `i3blocks` (`interval=15`)
* **Dependências:** `bluez-utils` (`bluetoothctl`), `noto-fonts-emoji`

### Funcionamento
Consulta o daemon BlueZ via `bluetoothctl` para exibir o estado do adaptador e do dispositivo conectado:
* **Adaptador desligado (`Powered: no`):** Exibe `BT OFF`.
* **Adaptador ligado sem dispositivos conectados:** Exibe `BT ON`.
* **Dispositivo conectado:** Captura o primeiro dispositivo ativo em `bluetoothctl devices Connected`, extrai o nome e consulta `bluetoothctl info <MAC>` para exibir o nível de bateria quando suportado (`🎧 <Nome> <Bateria>%` ou `🎧 <Nome>`).

---

## 4. `fans.sh`
* **Status:** Revisado e ativo
* **Execução:** Periódica pelo `i3blocks` (`interval=10`) e interativa via clique (`$BLOCK_BUTTON`)
* **Dependências:** `nbfc-linux` (AUR), `rofi`, `nerd-fonts`

### Funcionamento
Consulta `nbfc status -a` e extrai o percentual de rotação de `Fan #0` (CPU) e `Fan #1` (GPU) (`Current Fan Speed` em modo automático ou `Target Fan Speed` imediato em modo manual), exibindo `󰈐 <CPU>%/<GPU>%` (com destaque em `#E0AF68` quando alguma ventoinha atinge `>= 85%`). Caso o `nbfc_service` esteja inativo, encerra sem saída para ocultar o bloco da barra.
* **Clique esquerdo (`1`):** Abre o applet Rofi `~/.config/rofi/applets/bin/fan.sh`.

---

## 5. `network.sh`
* **Status:** Revisado e ativo
* **Execução:** Periódica pelo `i3blocks` (`interval=10`) e interativa via clique (`$BLOCK_BUTTON`)
* **Dependências:** `networkmanager` (`nmcli`, `nmtui`), `iproute2` (`ip`), `xclip`, `libnotify` (`notify-send`), `dunst`, `kitty`

### Funcionamento
Consulta o estado real das interfaces em uma única chamada (`nmcli -t -f STATE,TYPE,DEVICE,CONNECTION dev`), filtrando estritamente `$1 == "connected"` e ignorando interfaces virtuais/externas (`loopback` e `bridge`, como `lo` e `docker0`):
* **Sem conexão ativa:** Exibe `❌ Disconnected` em vermelho (`#FF5555`).
* **Cabo (`ethernet`):** Tem prioridade sobre Wi-Fi quando ambos estão ativos e exibe `🔌 Wired`.
* **Wi-Fi (`wifi`):** Lê a força do sinal em cache (`--rescan no`, sem forçar varredura de hardware) e exibe `🌐 <SSID> (<Sinal>%)`.
* **VPN / WireGuard:** Adiciona o indicador `🔒` ao final do status caso exista túnel ativo em paralelo.

### Interações com o Mouse (`$BLOCK_BUTTON`)
* **Clique esquerdo (`1`):** Abre o gerenciador de rede `nmtui` em uma janela do `kitty`.
* **Clique direito (`3`):** Obtém o endereço IPv4 local da interface principal via `ip -4`, copia para a área de transferência (`xclip`) e exibe confirmação via `notify-send`.

---

## 6. `weather.sh`
* **Status:** Revisado e ativo
* **Execução:** Periódica pelo `i3blocks` (`interval=900`)
* **Dependências:** `curl`, `python3`, `noto-fonts-emoji`

### Funcionamento
Consulta a API pública do **Open-Meteo** (sem necessidade de chave de API) para as coordenadas de **Torres Vedras, Portugal** (`latitude=39.0911`, `longitude=-9.2586`) e processa o JSON retornado via `python3`:
* **Extração e Arredondamento:** Lê `current_weather.temperature` e arredonda para o inteiro mais próximo (`round()`).
* **Mapeamento de Condições (Código WMO `weathercode`):**
  * `0` (Céu limpo): `☀️` (dia) / `🌙` (noite, via `is_day`)
  * `1, 2, 3` (Parcialmente nublado): `⛅` (dia) / `☁️` (noite)
  * `45, 48` (Nevoeiro): `🌫️`
  * `51, 53, 55, 61, 63, 65, 80, 81, 82` (Chuvisco / Chuva): `🌧️`
  * `>= 95` (Trovoada): `⛈️`
  * Outros códigos (Fallback): `🌡️`
* **Tratamento de Falha Silenciosa (`2>/dev/null || true`):** Caso não haja conexão com a internet ou a requisição `curl -sf` falhe, o script encerra sem saída para ocultar o bloco da barra em vez de exibir mensagens de erro.

---

## 7. `ytmusic.sh`
* **Status:** Revisado e ativo
* **Execução:** Acionado pelo atalho `$mod + Shift + y` no `i3` (workspace 9)
* **Dependências:** `firefox-pwa`, `i3-msg`, `libnotify` (`notify-send`)

### Funcionamento
Localiza dinamicamente o ULID do YouTube Music via `firefoxpwa profile list` (`grep`), verifica na árvore de janelas (`i3-msg -t get_tree`) se a classe `FFPWA-<SITE_ID>` já está aberta e só dispara `firefoxpwa site launch` caso ainda não exista.

---

## 8. `whatsapp.sh`
* **Status:** Revisado e ativo
* **Execução:** Acionado pelo atalho `$mod + Shift + w` no `i3` (workspace 8)
* **Dependências:** `firefox-pwa`, `i3-msg`, `libnotify` (`notify-send`)

### Funcionamento
Localiza dinamicamente o ULID do WhatsApp Web via `firefoxpwa profile list` (`grep`), verifica na árvore de janelas (`i3-msg -t get_tree`) se a classe `FFPWA-<SITE_ID>` já está aberta e só dispara `firefoxpwa site launch` caso ainda não exista.

---

## 9. `scratchpad.sh`
* **Status:** Revisado e ativo
* **Execução:** Acionado pelo atalho `$mod + +` no `i3`
* **Dependências:** `kitty`, `i3-msg`

### Funcionamento
Verifica na árvore de janelas (`i3-msg -t get_tree`) se já existe uma janela com `class="scratchpad"`. Caso não exista, abre uma nova janela em modo instância única (`kitty -1 --class scratchpad`), aguarda o registro pelo `i3` e executa `scratchpad show` padronizado em `80 ppt 85 ppt` centralizado.
