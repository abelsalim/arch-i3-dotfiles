local group = vim.api.nvim_create_augroup("DockerfileBatColors", { clear = true })

local function set_dockerfile_hl()
  vim.api.nvim_set_hl(0, "DockerfileImageTag", { fg = "#A6E22E" })
  vim.api.nvim_set_hl(0, "DockerfileListItem", { fg = "#E6DB74" })
end

set_dockerfile_hl()

vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = set_dockerfile_hl,
})

local function clear_window_matches()
  if vim.w.dockerfile_bat_matches then
    for _, id in ipairs(vim.w.dockerfile_bat_matches) do
      pcall(vim.fn.matchdelete, id)
    end
    vim.w.dockerfile_bat_matches = nil
  end
end

local function apply_window_matches()
  clear_window_matches()
  if vim.bo.filetype ~= "dockerfile" then
    return
  end

  vim.w.dockerfile_bat_matches = {
    vim.fn.matchadd("DockerfileImageTag", [=[\v^\s*FROM\s+(--\S+\s+)*[^:\s]+:\zs\S+]=], 20),
    vim.fn.matchadd("DockerfileListItem", [=[\v(^\s*(CMD|ENTRYPOINT|RUN|VOLUME|SHELL)\s+\[[^]]*)@<=(['"])[^'"]*\3]=], 20),
  }
end

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = group,
  callback = apply_window_matches,
})

return {}
