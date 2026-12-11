# Neovim (`nvim/`)

Configuração modular em Lua para Neovim 0.11+, gerenciada via `lazy.nvim`, com tema **Monokai Pro (Classic)** ajustado para replicar o destaque sintático do `bat` (`Monokai Extended`) e a paleta ANSI do terminal **Kitty** (`#1e1e1e`).

---

## Estrutura de Arquivos

```text
~/.config/nvim/
├── init.lua                              # Ponto de entrada, compatibilidade 0.11, bloqueio do Pyright e bootstrap do lazy.nvim
├── README.md                             # Documentação consolidada de arquitetura e atalhos
├── after/
│   └── queries/
│       └── python/
│           └── highlights.scm            # Regras Treesitter extras (classe/herança sublinhadas, self e exceções)
└── lua/
    ├── core/
    │   ├── options.lua                   # Opções globais, leader (<Space>), numeração relativa e indentação por linguagem
    │   └── keymaps.lua                   # Atalhos globais de edição, janelas, movimentação de linhas e comentários nativos
    └── plugins/
        ├── editor.lua                    # Telescope, Treesitter, Treesitter-Context, Autopairs e Which-Key
        ├── git.lua                       # Gitsigns com sinais e cores Monokai
        ├── lsp.lua                       # Mason, mason-lspconfig (lua_ls ativo, pyright bloqueado) e nvim-cmp
        ├── markdown.lua                  # render-markdown.nvim (preview estilo Obsidian + corretor ortográfico PT no modo Normal)
        ├── surround.lua                  # Manipulação de delimitadores (aspas, parênteses, colchetes, tags)
        ├── tools.lua                     # remote-nvim.nvim para edição remota via SSH/containers
        └── ui.lua                        # Monokai Pro, Nvim-Tree, Bufferline, Lualine, ToggleTerm e Indent-Blankline
```

---

## Atalhos com `<Space>` (`<leader>`)

Pressionar `<Space>` e aguardar `300 ms` abre o menu interativo do **Which-Key**.

| Atalho | Modo | Ação | Origem |
| :--- | :--- | :--- | :--- |
| `<Space> + ?` | Normal | Exibir ajuda de atalhos locais do buffer | `editor.lua` (Which-Key) |
| `<Space> + e` | Normal | Abrir ou fechar o explorador lateral (`NvimTree`) | `ui.lua` |
| `<Space> + o` | Normal | Alternar foco direto entre o arquivo atual e o `NvimTree` | `ui.lua` |
| `<Space> + x` | Normal | Fechar o buffer (aba) atual | `ui.lua` (Bufferline) |
| `<Space> + ff` | Normal | Buscar arquivos no projeto por nome | `editor.lua` (Telescope) |
| `<Space> + fg` | Normal | Buscar texto em todos os arquivos (`live_grep`) | `editor.lua` (Telescope) |
| `<Space> + fz` | Normal | Busca fuzzy dentro do arquivo aberto | `editor.lua` (Telescope) |
| `<Space> + mp` | Normal | Alternar renderização visual do Markdown (liga/desliga) | `markdown.lua` |
| `]s` / `[s` | Normal | Saltar para o próximo erro ortográfico / erro anterior (apenas `.md`) | `markdown.lua` (nativo) |
| `z=` / `zg` | Normal | Listar sugestões de correção / adicionar palavra ao dicionário pessoal | `markdown.lua` (nativo) |
| `<Space> + c` | Normal / Visual | Comentar ou descomentar linha / bloco selecionado | `keymaps.lua` (Motor nativo) |
| `<Space> + ya` | Normal | Copiar todo o conteúdo do arquivo para o clipboard | `keymaps.lua` |
| `<Space> + gs` | Normal | Executar `git status` em terminal flutuante | `keymaps.lua` (ToggleTerm) |
| `<Space> + hp` | Normal | Pré-visualizar trecho alterado no Git (`preview_hunk`) | `git.lua` (Gitsigns) |
| `<Space> + hb` | Normal | Exibir histórico/autor da linha (`git blame`) | `git.lua` (Gitsigns) |
| `<Space> + lx` | Normal | Listar diagnósticos e erros na janela Quickfix | `keymaps.lua` |
| `<Space> + r` | Normal | Recarregar `core.options` e `core.keymaps` | `keymaps.lua` |
| `<Space> + q` | Normal | Fechar janela atual (`:q`) | `keymaps.lua` |
| `<Space> + Q` | Normal | Sair forçado de todas as janelas sem salvar (`:qa!`) | `keymaps.lua` |

---

## Atalhos Globais (Fora do `<Space>`)

### Terminal, Janelas e Buffers

| Atalho | Modo | Ação |
| :--- | :--- | :--- |
| `Ctrl + '` | Normal / Inserção / Terminal | Abrir ou ocultar o terminal flutuante (`ToggleTerm`) |
| `Ctrl + \` seguido de `Ctrl + n` | Terminal | Entrar no modo Normal dentro do terminal (rolar/copiar logs; `i` volta a digitar) |
| `Ctrl + h` / `j` / `k` / `l` | Normal | Mover foco entre janelas (esquerda, baixo, cima, direita) |
| `Tab` / `Shift + Tab` | Normal | Avançar ou voltar entre os buffers abertos (`Bufferline`) |

### Edição, Movimentação de Linhas e Indentação

| Atalho | Modo | Ação |
| :--- | :--- | :--- |
| `Alt + j` / `Alt + k` | Normal / Visual | Mover linha atual ou bloco selecionado para baixo/cima reindentando |
| `>` / `<` ou `Tab` / `Shift + Tab` | Visual | Indentar ou recuar seleção mantendo o bloco selecionado |
| `gcc` | Normal | Comentar/descomentar a linha atual (nativo) |
| `gc` + movimento (ex.: `gc3j`, `gcip`) | Normal | Comentar intervalo de linhas ou parágrafo |
| `gbc` (Normal) / `gb` (Visual) | Normal / Visual | Comentar em bloco (`/* ... */`) |

### Delimitadores (`nvim-surround`)

| Atalho | Exemplo | Efeito |
| :--- | :--- | :--- |
| `ys{movimento}{char}` | `ysiw"` | Envolve a palavra atual com aspas duplas (`"palavra"`) |
| `cs{antigo}{novo}` | `cs'"` | Troca aspas simples ao redor por aspas duplas |
| `ds{char}` | `ds)` | Remove os parênteses ao redor do texto |

### Git, Autocompletar (`nvim-cmp`) e LSP Nativo (0.11+)

| Atalho | Modo / Contexto | Ação |
| :--- | :--- | :--- |
| `]c` / `[c` | Normal (Git) | Saltar para a próxima alteração / alteração anterior no arquivo |
| `Ctrl + Space` | Inserção | Abrir menu de autocompletar manualmente |
| `Tab` / `Shift + Tab` | Inserção (menu aberto) | Selecionar próximo item / item anterior no autocompletar |
| `Enter` | Inserção (menu aberto) | Confirmar sugestão selecionada |
| `K` | Normal (LSP ativo) | Mostrar documentação flutuante do símbolo sob o cursor |
| `gd` | Normal (LSP ativo) | Ir para a definição do símbolo |
| `grn` / `gra` / `grr` | Normal (LSP ativo) | Renomear símbolo / Code Actions / Listar referências |

### Operações Remotas (`remote-nvim.nvim`)

* `:RemoteStart` — Conectar via SSH ou Devcontainer e abrir projeto remoto no Neovim.
* `:RemoteInfo` / `:RemoteStop` / `:RemoteCleanup` — Gerenciar sessões e cache remoto.

---

## Dependências no Arch Linux

```bash
sudo pacman -S neovim git base-devel tree-sitter-cli ripgrep fd curl tar unzip xclip lua-language-server
```