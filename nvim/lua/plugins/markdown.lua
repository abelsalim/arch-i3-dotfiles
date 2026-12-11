return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    ft = { "markdown" },
    keys = {
      { "<leader>mp", "<cmd>RenderMarkdown toggle<cr>", desc = "Alternar preview Markdown" },
    },
    opts = {
      -- Renderiza nos modos Normal, Command e Terminal; no Insert exibe o Markdown bruto
      render_modes = { "n", "c", "t" },
      -- Impede o plugin de revelar a sintaxe bruta sob o cursor no modo Normal
      anti_conceal = {
        enabled = false,
      },
      -- Mantém caracteres ocultos (**, #, `) escondidos sob o cursor em Normal/Visual/Command
      win_options = {
        conceallevel = { default = 0, rendered = 3 },
        concealcursor = { default = "", rendered = "nvc" },
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)

      -- Garante visual limpo (sem listchars) e trava concealcursor no buffer Markdown
      vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
        pattern = { "markdown", "*.md" },
        callback = function()
          vim.opt_local.list = false
          vim.opt_local.conceallevel = 3
          vim.opt_local.concealcursor = "nvc"
          vim.opt_local.spell = true
          vim.opt_local.spelllang = "pt"
        end,
      })
    end,
  },
}
