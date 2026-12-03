# Arch Linux i3 Dotfiles (`arch-i3-dotfiles`)

Conjunto modular de configurações para **Arch Linux** com gerenciador de janelas **i3wm**, terminal **Kitty**, lançador **Rofi**, editor **Neovim** e shell **Zsh**, unificados sob a paleta **Monokai Pro** (`#1e1e1e`).

## Módulos e Documentação

Cada módulo possui seu próprio `README.md` detalhando arquitetura, dependências e mapa completo de atalhos:

| Módulo | Caminho de Destino | Descrição | Documentação | 
| ----- | ----- | ----- | ----- | 
| **i3wm** | `~/.config/i3/` | Configuração do gerenciador de janelas, `i3blocks` e scripts de status (bateria, rede, clima, Bluetooth) | [`i3/README.md`](./i3/README.md) · [`i3/script/README.md`](./i3/script/README.md) | 
| **Rofi** | `~/.config/rofi/` | Lançador de aplicações (`type-1`) e applet de mídia (`mpv.sh`) enxutos sem dependências AUR | [`rofi/README.md`](./rofi/README.md) | 
| **Kitty** | `~/.config/kitty/` | Terminal acelerado por GPU com fonte `JetBrains Mono` e paleta ANSI sincronizada ao Monokai Pro | [`kitty/README.md`](./kitty/README.md) | 
| **Neovim** | `~/.config/nvim/` | Configuração modular em Lua (Neovim 0.11+) com `lazy.nvim`, Treesitter (`Monokai Extended`), LSP e terminal flutuante | [`nvim/README.md`](./nvim/README.md) | 
| **Zsh** | `~/` e `~/.zsh/` | Aliases, funções utilitárias, fluxos de trabalho Python/Odoo e `.rgignore` | [`zsh/README.md`](./zsh/README.md) | 

## Requisitos no Arch Linux

1. **Instale os pacotes oficiais necessários:**

   ```
   sudo pacman -S --needed \
     i3-wm i3blocks i3lock rofi kitty neovim zsh bat \
     git base-devel tree-sitter-cli ripgrep fd fzf \
     curl tar unzip xclip playerctl bluez-utils \
     lua-language-server ttf-jetbrains-mono-nerd
   
   
   
   ```

2. **Instale o Oh My Zsh (caso esteja em uma máquina nova):**

   Siga as instruções de instalação disponíveis no [site oficial do Oh My Zsh](https://ohmyz.sh/).

## Instalação Rápida

1. **Clone o repositório (branch `main`):**

   ```
   git clone -b main https://github.com/abelsalim/arch-i3-dotfiles.git ~/code/arch-i3-dotfiles
   cd ~/code/arch-i3-dotfiles
   
   
   
   ```

2. **Vincule os módulos via links simbólicos (substituindo as pastas/arquivos locais):**

   ```
   mkdir -p ~/.config
   
   # Módulos de ~/.config (i3, rofi, kitty, nvim)
   for mod in i3 rofi kitty nvim; do
     rm -rf ~/.config/$mod && \
     ln -s ~/code/arch-i3-dotfiles/$mod ~/.config/$mod
   done
   
   # Arquivos do Zsh na pasta pessoal (~/)
   for item in .zshrc .zsh .rgignore; do
     rm -rf ~/$item && \
     ln -s ~/code/arch-i3-dotfiles/zsh/$item ~/$item
   done
   
   
   
   ```

3. **Inicialize os plugins e parsers do Neovim:**

   ```
   nvim --headless "+Lazy! restore" "+TSInstallSync python lua vim vimdoc sql" +qa
   
   
   
   ```

4. **Recarregue o ambiente:**

   * **i3wm:** pressione `$mod + Shift + r`

   * **Kitty:** pressione `Ctrl + Shift + F5`

   * **Zsh:** execute `source ~/.zshrc` (ou o alias `sz`)

## Licença

Distribuído sob a licença contida em [`LICENSE`](./LICENSE).