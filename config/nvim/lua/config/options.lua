-- Loaded from init.lua before lazy.nvim starts, so plugin specs can read these.
-- (LazyVim used to source this automatically; on plain lazy.nvim it must be
-- required explicitly, otherwise every setting here is silently ignored.)

-- LSP server to use for Ruby
vim.g.ruby_lsp = "ruby_lsp"

-- Formatter/linter LSP for Ruby: "standardrb", "rubocop", or nil for neither
vim.g.ruby_formatter = "standardrb"
