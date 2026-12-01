-- Treesitter for better syntax highlighting
-- Uses the `main` branch, a rewrite with a new API: parsers are installed via
-- require("nvim-treesitter").install() and highlighting is enabled per buffer
-- with vim.treesitter.start() (there is no `configs` module or setup() options).
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  dependencies = { "OXY2DEV/markview.nvim" },
  lazy = false,
  config = function()
    local ts = require("nvim-treesitter")

    -- Was `ensure_installed`; install() is async and a no-op for installed parsers
    local ensure_installed = {
      "lua",
      "vim",
      "vimdoc",
      "javascript",
      "typescript",
      "python",
      "rust",
      "ruby",
      "go",
      "c",
      "cpp",
      "html",
      "css",
      "json",
      "make",
      "terraform",
      "yaml",
      "markdown",
      "markdown_inline",
    }

    -- A language needs *both* a parser and its queries, and install() short-circuits
    -- on the parser alone. A parser installed before its queries were linked (e.g.
    -- left over from the master branch) therefore stays permanently query-less: the
    -- buffer parses, but highlights nothing. Force a reinstall of exactly those.
    local function installed_set(kind)
      local set = {}
      for _, lang in ipairs(ts.get_installed(kind)) do
        set[lang] = true
      end
      return set
    end

    local has_parser, has_queries = installed_set(), installed_set("queries")
    local incomplete = vim.tbl_filter(function(lang)
      return has_parser[lang] and not has_queries[lang]
    end, ensure_installed)

    ts.install(ensure_installed)
    if #incomplete > 0 then
      ts.install(incomplete, { force = true })
    end

    -- Open files unfolded; folds are still available via zc/za etc.
    vim.o.foldlevelstart = 99

    local function enable_treesitter(buf, lang)
      vim.treesitter.start(buf, lang)
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      vim.api.nvim_buf_call(buf, function()
        vim.wo[0][0].foldmethod = "expr"
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end)
    end

    -- Was `highlight = { enable = true }` + `auto_install = true`
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end
        -- Same parser-vs-queries caveat as above: only treat a language as ready
        -- when its queries are present too, otherwise fall through and install it.
        if installed_set("queries")[lang] then
          enable_treesitter(args.buf, lang)
        elseif vim.tbl_contains(ts.get_available(), lang) then
          ts.install({ lang }, { force = installed_set()[lang] }):await(function(err)
            if not err and vim.api.nvim_buf_is_valid(args.buf) then
              enable_treesitter(args.buf, lang)
            end
          end)
        end
      end,
    })
  end,
}
