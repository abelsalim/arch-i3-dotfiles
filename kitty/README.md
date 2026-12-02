# Configuração do Kitty Terminal

Configuração minimalista do emulador de terminal **Kitty**, mapeada via link simbólico em `~/.config/kitty`.

---

## Estrutura e Mapeamento

```text
kitty/
├── kitty.conf    ──► ~/.config/kitty/kitty.conf
└── README.md     (documentação do módulo)
```

---

## Principais Definições (`kitty.conf`)

* **Fonte:** `JetBrains Mono` (`16.0pt`), com variantes `bold`, `italic` e `bold_italic` em modo `auto`.
* **Áudio:** Sino de terminal desativado (`enable_audio_bell no`).
* **Tema:** Paleta **Monokai Extended** (`#f92672`, `#a6e22e`, `#e6db74`, `#66d9ef`, `#ae81ff`, `#75715e`) sobre fundo neutro escuro `#1e1e1e`, alinhada ao tema padrão do `bat` usado nos previews do `fzf`.
* **Recarga rápida:** Pressione `Ctrl + Shift + F5` para aplicar alterações no `kitty.conf` sem reiniciar o terminal.

---

## Dependências

```bash
sudo pacman -S kitty ttf-jetbrains-mono-nerd
```