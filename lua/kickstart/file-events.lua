-- Lazy-load events for plugins that work on file buffers (LSP, git signs, linting,
-- indent guides).
--
-- Normally they load on BufReadPre/BufNewFile. But when Neovim is started with a
-- file argument, that would run all of their setup before the first screen is
-- drawn. In that case load them on VeryLazy instead (right after the UI is up);
-- each of these plugins attaches to buffers that are already open when it loads.
return function()
  if vim.fn.argc(-1) > 0 then
    return { 'VeryLazy' }
  end
  return { 'BufReadPre', 'BufNewFile' }
end
