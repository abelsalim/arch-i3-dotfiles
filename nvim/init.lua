-- Compatibilidade Treesitter para Neovim 0.11+
if vim.fn.has("nvim-0.11") == 1 then
  vim.treesitter.ft_to_lang = function(ft)
    return vim.treesitter.language.get_lang(ft) or ft
  end
end

-- Bloqueia Pyright globalmente (Neovim 0.11+)
vim.lsp.config("pyright", {
  enabled = false,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "python" },
  callback = function()
    for _, client in pairs(vim.lsp.get_clients({ name = "pyright" })) do
      client.stop()
    end
  end,
})

-- Carrega opções e atalhos base
require("core.options")
require("core.keymaps")

-- Bootstrap do lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Carrega os plugins de lua/plugins/
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
})
