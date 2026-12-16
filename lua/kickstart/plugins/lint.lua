return {

  { -- Linting
    'mfussenegger/nvim-lint',
    event = require 'kickstart.file-events'(),
    config = function()
      local lint = require 'lint'
      lint.linters_by_ft = {
        markdown = { 'markdownlint' },
      }

      -- To allow other plugins to add linters to require('lint').linters_by_ft,
      -- instead set linters_by_ft like this:
      -- lint.linters_by_ft = lint.linters_by_ft or {}
      -- lint.linters_by_ft['markdown'] = { 'markdownlint' }
      --
      -- However, note that this will enable a set of default linters,
      -- which will cause errors unless these tools are available:
      -- {
      --   clojure = { "clj-kondo" },
      --   dockerfile = { "hadolint" },
      --   inko = { "inko" },
      --   janet = { "janet" },
      --   json = { "jsonlint" },
      --   markdown = { "vale" },
      --   rst = { "vale" },
      --   ruby = { "ruby" },
      --   terraform = { "tflint" },
      --   text = { "vale" }
      -- }
      --
      -- You can disable the default linters by setting their filetypes to nil:
      -- lint.linters_by_ft['clojure'] = nil
      -- lint.linters_by_ft['dockerfile'] = nil
      -- lint.linters_by_ft['inko'] = nil
      -- lint.linters_by_ft['janet'] = nil
      -- lint.linters_by_ft['json'] = nil
      -- lint.linters_by_ft['markdown'] = nil
      -- lint.linters_by_ft['rst'] = nil
      -- lint.linters_by_ft['ruby'] = nil
      -- lint.linters_by_ft['terraform'] = nil
      -- lint.linters_by_ft['text'] = nil

      -- Create autocommand which carries out the actual linting
      -- on the specified events.
      local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
      -- Only run linters that are installed, so a missing tool (e.g. markdownlint)
      -- doesn't raise an error every time a buffer is entered. The check is cached
      -- per session (restart after installing a linter): a failed executable()
      -- lookup takes ~0.3s on Windows with a long PATH.
      local installed = {}
      local function is_installed(name)
        if installed[name] == nil then
          local linter = lint.linters[name]
          if type(linter) == 'function' then
            linter = linter()
          end
          local cmd = linter and linter.cmd
          if type(cmd) == 'function' then
            cmd = cmd()
          end
          installed[name] = type(cmd) == 'string' and vim.fn.executable(cmd) == 1
        end
        return installed[name]
      end
      local function try_lint()
        local names = vim.tbl_filter(is_installed, lint.linters_by_ft[vim.bo.filetype] or {})
        if #names > 0 then
          lint.try_lint(names)
        end
      end

      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = try_lint,
      })
      -- Lint the buffer that was already open when this loaded.
      try_lint()
    end,
  },
}
