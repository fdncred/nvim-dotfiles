-- Treesitter: parser installs and highlighting.
--
-- This uses the `main` branch of nvim-treesitter, which supports Neovim 0.12+.
-- The old `master` branch is archived and breaks on 0.12 (markdown injections
-- crash the highlighter with "attempt to call method 'range'").
--
-- `main` builds parsers with the tree-sitter CLI, so it needs `tree-sitter`
-- 0.26.1 or later on PATH plus a C compiler. Check with `:checkhealth nvim-treesitter`.
-- See `:help nvim-treesitter`.

-- Parsers to install. Installing is a no-op when a parser is already present.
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
      require('nvim-treesitter').install(languages)

      -- To test a locally built nu parser (e.g. from a tree-sitter-nu checkout),
      -- point NU_TREE_SITTER_PARSER at the compiled library. The installed
      -- queries must match that parser's node types, or highlighting fails.
      local nu_parser = vim.env.NU_TREE_SITTER_PARSER
      if nu_parser and nu_parser ~= '' then
        local ok, err = pcall(vim.treesitter.language.add, 'nu', { path = vim.fn.expand(nu_parser) })
        if not ok then
          vim.notify('NU_TREE_SITTER_PARSER: ' .. tostring(err), vim.log.levels.WARN)
        end
      end

      -- Start treesitter highlighting for every filetype that has a parser.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('kickstart-treesitter-start', { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if lang and vim.treesitter.language.add(lang) then
            -- pcall: a query that doesn't match its parser falls back to regex syntax.
            pcall(vim.treesitter.start, args.buf, lang)
          end
        end,
      })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
