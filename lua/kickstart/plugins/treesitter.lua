-- Treesitter: parser installs and highlighting.
--
-- This uses the `main` branch of nvim-treesitter, which supports Neovim 0.12+.
-- The old `master` branch is archived and breaks on 0.12 (markdown injections
-- crash the highlighter with "attempt to call method 'range'").
--
-- On `main`, highlighting is Neovim's built-in vim.treesitter: the FileType
-- autocmd below starts it for any buffer whose language has a working parser
-- and highlight query, and leaves everything else on regular vim syntax.
--
-- `main` builds parsers with the tree-sitter CLI, so it needs `tree-sitter`
-- 0.26.1 or later on PATH plus a C compiler. Check with `:checkhealth nvim-treesitter`.
-- See `:help nvim-treesitter`.

-- Parsers to keep installed. Missing ones are installed right after startup.
local languages = {
  'bash',
  'c',
  'csv',
  'diff',
  'html',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'nu',
  'query',
  'rust',
  'toml',
  'vim',
  'vimdoc',
  'xml',
}

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    -- `main` does not support lazy-loading.
    lazy = false,
    build = ':TSUpdate',
    dependencies = {
      -- Adds `nurfile` filetype detection. Its queries are shadowed by the
      -- ones nvim-treesitter installs, which match the installed nu parser.
      { 'nushell/tree-sitter-nu' },
    },
    config = function()
      local ok, ts = pcall(require, 'nvim-treesitter')
      if not ok or type(ts.install) ~= 'function' then
        vim.notify('nvim-treesitter is not on the `main` branch yet; run :Lazy sync and restart', vim.log.levels.WARN)
        return
      end

      ts.setup {}

      -- Install any missing parsers after startup, so it never delays the first screen.
      vim.api.nvim_create_autocmd('User', {
        pattern = 'VeryLazy',
        once = true,
        callback = function()
          local installed = {}
          for _, lang in ipairs(ts.get_installed 'parsers') do
            installed[lang] = true
          end
          local missing = vim.tbl_filter(function(lang)
            return not installed[lang]
          end, languages)
          if #missing == 0 then
            return
          end
          -- Without the CLI every install fails with one error per parser, on every
          -- startup, so say it once instead. (Only checked when something is missing.)
          if vim.fn.executable 'tree-sitter' == 0 then
            vim.notify(
              ('nvim-treesitter: %d parser(s) missing (%s). Install the tree-sitter CLI 0.26.1+ '
                .. '(macOS: brew install tree-sitter-cli) and a C compiler, then restart.'):format(
                #missing,
                table.concat(missing, ', ')
              ),
              vim.log.levels.WARN
            )
            return
          end
          ts.install(missing)
        end,
      })

      -- To test a locally built nu parser (e.g. from a tree-sitter-nu checkout),
      -- point NU_TREE_SITTER_PARSER at the compiled library. The installed
      -- queries must match that parser's node types, or highlighting fails.
      local nu_parser = vim.env.NU_TREE_SITTER_PARSER
      if nu_parser and nu_parser ~= '' then
        local ok_nu, err = pcall(vim.treesitter.language.add, 'nu', { path = vim.fn.expand(nu_parser) })
        if not ok_nu then
          vim.notify('NU_TREE_SITTER_PARSER: ' .. tostring(err), vim.log.levels.WARN)
        end
      end

      -- Start treesitter highlighting for every filetype that has a parser.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('kickstart-treesitter-start', { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then
            return
          end
          local ok_parser, has_parser = pcall(vim.treesitter.language.add, lang)
          if not (ok_parser and has_parser) then
            return
          end
          -- Skip languages whose highlight query is missing or doesn't compile
          -- against the installed parser, instead of erroring on every redraw.
          local ok_query, query = pcall(vim.treesitter.query.get, lang, 'highlights')
          if not ok_query or not query then
            return
          end
          pcall(vim.treesitter.start, args.buf, lang)
        end,
      })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
