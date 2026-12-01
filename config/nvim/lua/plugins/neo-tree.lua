return {
  "nvim-neo-tree/neo-tree.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  config = function()
    require("neo-tree").setup({
      -- Add your neo-tree configuration here if needed
    })
    vim.keymap.set('n', '<leader>e', ':Neotree toggle<CR>')
  end,
}

