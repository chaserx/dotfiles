-- Color scheme
return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      flavour = "macchiato", -- latte, frappe, macchiato, mocha
      integrations = {
        cmp = true,
        gitsigns = true,
        treesitter = true,
        native_lsp = { enabled = true },
      },
    })

    vim.cmd.colorscheme "catppuccin-macchiato"
  end
}
