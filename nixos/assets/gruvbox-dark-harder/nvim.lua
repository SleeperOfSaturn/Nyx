local M = {}

function M.setup()
  vim.o.background = "dark"

  require("gruvbox").setup({
    contrast = "hard",
    terminal_colors = true,
    transparent_mode = false,
    palette_overrides = {
      dark0_hard = "#101111",
    },
  })

  vim.cmd.colorscheme("gruvbox")
end

return M
