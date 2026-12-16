-- topiary only knows Nushell once topiary-nushell is set up (TOPIARY_CONFIG_FILE /
-- TOPIARY_LANGUAGE_DIR). Probe once per session and skip nu formatting if it can't,
-- instead of failing (or warning) on every save.
local topiary_formats_nu
local function nu_formatters()
  if topiary_formats_nu == nil then
    local ok, res = pcall(function()
      return vim.system({ 'topiary', 'format', '--language', 'nu' }, { stdin = 'ls\n', text = true }):wait(3000)
    end)
    topiary_formats_nu = ok and res.code == 0
  end
  return topiary_formats_nu and { 'topiary_nu' } or {}
end

-- Prefer the real executable from mason's package dir over its bin/*.cmd shim:
-- on Windows the shim spawns cmd.exe first and is ~3x slower (enough to hit
-- format_on_save's timeout). Elsewhere this just falls back to `name` on PATH.
local function mason_exe(name)
  for _, root in ipairs { 'mason-packages', 'mason' } do
    local exe = vim.fs.joinpath(vim.fn.stdpath 'data', root, 'packages', name, name .. '.exe')
    if vim.uv.fs_stat(exe) then
      return exe
    end
  end
  return name
end

return {
  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_fallback = true }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        local disable_filetypes = { c = true, cpp = true }
        return {
          -- 500ms is too short on Windows, where mason's stylua.cmd shim alone can take 0.5-2s.
          timeout_ms = 2500,
          lsp_fallback = not disable_filetypes[vim.bo[bufnr].filetype],
        }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        nu = nu_formatters,
        -- Conform can also run multiple formatters sequentially
        -- python = { "isort", "black" },
        --
        -- You can use a sub-list to tell conform to run *until* a formatter
        -- is found.
        -- javascript = { { "prettierd", "prettier" } },
      },
      formatters = {
        stylua = {
          command = function()
            return mason_exe 'stylua'
          end,
        },
        topiary_nu = {
          command = 'topiary',
          args = { 'format', '--language', 'nu' },
        },
      },
    },
  },
}
-- vim: ts=2 sts=2 sw=2 et
