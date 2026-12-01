-- LSP Support

local lsp = vim.g.ruby_lsp or "ruby_lsp"
local formatter = vim.g.ruby_formatter or "standardrb"

return {
  {
    -- mason moved orgs; williamboman/* is archived and only works via redirect
    "mason-org/mason.nvim",
    lazy = false,
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    lazy = false,
    -- `ensure_installed` belongs inside `opts`; as a top-level spec key lazy.nvim
    -- silently ignored it, which is why mason had nothing installed.
    opts = {
      ensure_installed = {
        'ts_ls',
        'rust_analyzer',
        'lua_ls',
        'pyright',
        'gopls',
      },
      -- v2 renamed `auto_install` and turns it on by default. We enable servers
      -- ourselves below, so leave mason-lspconfig out of it.
      automatic_enable = false,
    },
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = {
      -- "hrsh7th/cmp-nvim-lsp",
      "saghen/blink.cmp",
      "mason-org/mason.nvim",
    },
    opts = {
      servers = {
        lua_ls = {},
        ts_ls = {},
        pyright = {},
        gopls = {},
        ruby_lsp = {
          mason = false,
          cmd = { "mise", "x", "--", "bundle", "exec", "ruby-lsp" },
          enabled = lsp == "ruby_lsp",
        },

        standardrb = {
          mason = false,
          cmd = { "mise", "x", "--", "standardrb", "--lsp" },
          enabled = formatter == "standardrb",
        },

        rubocop = {
          mason = false,
          cmd = { "mise", "x", "--", "rubocop", "--lsp" },
          enabled = formatter == "rubocop"
        }
      },
    },
    config = function(_, opts)
      -- Neovim 0.11+ uses vim.lsp.config() and vim.lsp.enable() instead of lspconfig
      for server, config in pairs(opts.servers) do
        -- `enabled` and `mason` are our own switches, not vim.lsp.Config fields.
        -- Strip them before handing the table to vim.lsp.config(), and actually
        -- honour `enabled` -- previously every server was enabled unconditionally,
        -- so standardrb and rubocop were spawned (and crashed) in every Ruby buffer.
        local enabled = config.enabled ~= false
        config.enabled, config.mason = nil, nil

        if enabled then
          -- passing config.capabilities to blink.cmp merges with the capabilities in your
          -- `opts[server].capabilities, if you've defined it
          config.capabilities = require('blink.cmp').get_lsp_capabilities(config.capabilities)

          -- Configure the server with custom settings
          vim.lsp.config(server, config)

          -- Enable filetype-based activation of the server
          vim.lsp.enable(server)
        end
      end

      -- K is mapped to vim.lsp.buf.hover() by Neovim's own defaults since 0.11
      vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, {})
      vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
      vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
      vim.keymap.set("n", "<leader>gf", vim.lsp.buf.format, {})
      vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, {})
    end
  },
}

