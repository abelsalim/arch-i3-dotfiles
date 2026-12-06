return {
  -- Telescope (busca de arquivos e texto)
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Buscar Arquivos" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Buscar Texto" })
      vim.keymap.set("n", "<leader>fz", builtin.current_buffer_fuzzy_find, { desc = "Filtro Interno" })

      require("telescope").setup({
        defaults = {
          preview = { treesitter = false }, -- Compatibilidade Neovim 0.11
        },
      })
    end,
  },

  -- Treesitter (destaque e indentação sintática)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local parsers = { "lua", "vim", "vimdoc", "python", "javascript", "c", "zig", "sql", "markdown", "markdown_inline" }
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if ok then
        configs.setup({
          ensure_installed = parsers,
          highlight = { enable = true },
          indent = { enable = true },
        })
      else
        require("nvim-treesitter").setup({})
        vim.api.nvim_create_autocmd("FileType", {
          callback = function(args)
            pcall(vim.treesitter.start, args.buf)
          end,
        })
      end
    end,
  },

  -- Sticky Scroll / Contexto fixo no topo
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "BufReadPre",
    opts = {
      enable = true,
      max_lines = 3,
      trim_scope = "outer",
      mode = "cursor",
      zindex = 20,
    },
  },

  -- Fechamento automático de pares (comentários usam motor nativo gc/gcc do Neovim 0.11)
  { "windwp/nvim-autopairs", config = true },

  -- Which-Key (guia visual de atalhos)
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { preset = "modern" },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Ajuda Atalhos",
      },
    },
  },
}
