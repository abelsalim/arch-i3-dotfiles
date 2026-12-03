return {
  -- Tema Monokai Pro (Classic) ajustado para replicar o Monokai Extended do bat
  {
    "loctvl842/monokai-pro.nvim",
    priority = 1000,
    config = function()
      local pink   = "#f92672"
      local green  = "#a6e22e"
      local yellow = "#e6db74"
      local orange = "#fd971f"
      local purple = "#ae81ff"
      local cyan   = "#66d9ef"
      local white  = "#f8f8f2"
      local gray   = "#75715e"

      require("monokai-pro").setup({
        filter = "classic",
        transparent_background = true,
        background_clear = { "nvim-tree", "telescope", "which-key", "float_win" },
        styles = {
          comment       = { italic = false },
          keyword       = { italic = false },
          type          = { italic = false },
          storageclass  = { italic = false },
          structure     = { italic = false },
          parameter     = { italic = false },
          annotation    = { italic = false },
          tag_attribute = { italic = false },
        },
        override = function()
          return {
            -- Palavras-chave (def, class, if, for, in, and, not, return, raise, from, import)
            ["@keyword"]             = { fg = pink, italic = false },
            ["@keyword.function"]    = { fg = pink, italic = false },
            ["@keyword.type"]        = { fg = pink, italic = false },
            ["@keyword.return"]      = { fg = pink, italic = false },
            ["@keyword.conditional"] = { fg = pink, italic = false },
            ["@keyword.repeat"]      = { fg = pink, italic = false },
            ["@keyword.import"]      = { fg = pink, italic = false },
            ["@keyword.exception"]   = { fg = pink, italic = false },
            ["@keyword.operator"]    = { fg = pink, italic = false },
            ["@operator"]            = { fg = pink },

            -- Pontuação estrutural: (), [], {}, vírgulas, dois-pontos e -> em branco
            ["@punctuation.bracket"]   = { fg = white },
            ["@punctuation.delimiter"] = { fg = white },
            ["@punctuation.special"]   = { fg = white },

            -- Funções, métodos e builtins
            ["@function"]             = { fg = green, italic = false },
            ["@function.method"]      = { fg = green, italic = false },
            ["@function.builtin"]     = { fg = cyan, italic = false },
            ["@function.call"]        = { fg = white },
            ["@function.method.call"] = { fg = white },
            ["@constructor"]          = { fg = white },

            -- Tipos, builtins (list, dict, str, int) e exceções (Exception)
            ["@type"]                   = { fg = white, italic = false },
            ["@type.builtin"]           = { fg = green, italic = false },
            ["@type.exception.builtin"] = { fg = cyan, italic = false },
            ["@type.class.def"]         = { fg = cyan, underline = true },
            ["@type.class.super"]       = { fg = green, underline = true },

            -- Parâmetros (incluindo self na assinatura) e kwargs (comodel_name=, order=)
            ["@variable.parameter"]         = { fg = orange, italic = false },
            ["@variable.parameter.builtin"] = { fg = orange, italic = false },

            -- Variáveis comuns, módulos e self no corpo da função
            ["@variable"]                = { fg = white },
            ["@variable.member"]         = { fg = white },
            ["@variable.builtin.python"] = { fg = white },
            ["@module"]                  = { fg = white },
            ["@module.builtin"]          = { fg = white },
            ["@constant"]                = { fg = white },

            -- Decorators (@api.model, @api.onchange)
            ["@attribute"]         = { fg = white },
            ["@attribute.builtin"] = { fg = white },

            -- Booleanos, None, números e formatadores (%s)
            ["@boolean"]          = { fg = purple },
            ["@constant.builtin"] = { fg = purple },
            ["@number"]           = { fg = purple },
            ["@number.float"]     = { fg = purple },
            ["@string.escape"]    = { fg = purple },
            ["@string.special"]   = { fg = purple },

            -- Strings e comentários
            ["@string"]  = { fg = yellow },
            ["@comment"] = { fg = gray, italic = false },

            -- Guias visuais
            Whitespace  = { fg = "#3b3a32" },
            ColorColumn = { bg = "#272822" },
          }
        end,
      })

      vim.cmd.colorscheme("monokai-pro")
    end,
  },

  -- Nvim-Tree (Explorador lateral direito)
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local api = require("nvim-tree.api")

      require("nvim-tree").setup({
        sync_root_with_cwd = true,
        respect_buf_cwd = true,
        update_focused_file = { enable = true, update_root = false },
        view = { width = 30, side = "right" },
        on_attach = function(bufnr)
          api.config.mappings.default_on_attach(bufnr)
          -- Libera Ctrl+k para manter navegação entre janelas (Ctrl+h/j/k/l) consistente
          pcall(vim.keymap.del, "n", "<C-k>", { buffer = bufnr })
        end,
      })

      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Abrir/Fechar Explorador" })

      vim.keymap.set("n", "<leader>o", function()
        if vim.bo.filetype == "NvimTree" then
          vim.cmd("wincmd p")
        else
          api.tree.focus()
        end
      end, { desc = "Focar Explorador/Arquivo" })

      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          api.tree.open()
          vim.cmd("wincmd p")
        end,
      })
    end,
  },

  -- Bufferline (Abas de buffers)
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("bufferline").setup({
        options = {
          mode = "buffers",
          offsets = {
            { filetype = "NvimTree", text = "Explorador", text_align = "center", separator = true },
          },
        },
      })
      vim.keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", { desc = "Próximo Buffer" })
      vim.keymap.set("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { desc = "Buffer Anterior" })
      vim.keymap.set("n", "<leader>x", ":bdelete<CR>", { desc = "Fechar Buffer" })
    end,
  },

  -- Lualine (Barra de Status)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local sep_left  = vim.fn.nr2char(0xe0bc)
      local sep_right = vim.fn.nr2char(0xe0be)

      require("lualine").setup({
        options = {
          theme = "auto",
          section_separators = { left = sep_left, right = sep_right },
          component_separators = "",
          globalstatus = true,
        },
        sections = {
          lualine_a = { { "mode", separator = { right = sep_left }, padding = { left = 1, right = 0 } } },
          lualine_b = {
            { "filename", icon = vim.fn.nr2char(0xf021a) },
            { "branch", icon = vim.fn.nr2char(0xf408) },
          },
          lualine_x = {
            {
              function()
                local clients = vim.lsp.get_clients({ bufnr = 0 })
                return next(clients) ~= nil and clients[1].name or "No LSP"
              end,
              icon = vim.fn.nr2char(0xf085) .. " LSP ~",
              color = { fg = "#ffffff", gui = "bold" },
            },
          },
        },
      })
    end,
  },

  -- ToggleTerm (Terminal flutuante via Ctrl + ')
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    config = function()
      require("toggleterm").setup({
        open_mapping = [[<C-'>]],
        insert_mappings = true,
        terminal_mappings = true,
        direction = "float",
        float_opts = { border = "curved" },
      })
    end,
  },

  -- Indent Blankline (guias verticais de escopo sem sublinhado)
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {
      scope = {
        show_start = false, -- troque para true se quiser o sublinhado também no if/for
        include = {
          node_type = {
            python = {
              "if_statement",
              "for_statement",
              "while_statement",
              "try_statement",
              "with_statement",
            },
          },
        },
      },
    },
  },
}
