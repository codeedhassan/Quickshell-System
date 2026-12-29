-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- follow the system theme live
local dir = vim.env.HOME .. "/.cache/theme"
local watcher, timer = vim.uv.new_fs_event(), vim.uv.new_timer()
vim.fn.mkdir(dir, "p")
watcher:start(dir, {}, function(_, file)
  if file ~= "nvim" then
    return
  end
  timer:start(
    150,
    0,
    vim.schedule_wrap(function()
      local f = io.open(dir .. "/nvim")
      if not f then
        return
      end
      local name = f:read("*l")
      f:close()
      if name and name ~= "" then
        local ok, err = pcall(vim.cmd.colorscheme, name)
        if not ok then
          vim.notify(err, vim.log.levels.ERROR)
        end
      end
    end)
  )
end)
