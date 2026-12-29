local name = "base46-tokyonight"
local file = io.open(os.getenv("HOME") .. "/.cache/theme/nvim")
if file then
  name = file:read("*l") or name
  file:close()
end

return {
  { "AvengeMedia/base46", lazy = true, opts = {} },
  { "LazyVim/LazyVim", opts = { colorscheme = name } },
}
