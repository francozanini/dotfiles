-- ============================================================
-- C / C++
-- Build + run for CMake projects. LSP (clangd, neocmake), format-on-save and
-- treesitter parsers live in init.lua alongside the other languages.
-- ============================================================
--
-- Assumes the layout from CMakePresets.json: `build/<preset>/`, and an
-- executable named after the project directory (e.g. colony/ → build/debug/colony).

local preset = 'debug'

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-cpp', { clear = true }),
  pattern = { 'c', 'cpp', 'cmake' },
  callback = function(args)
    local root = vim.fs.root(args.buf, 'CMakePresets.json')
    if not root then return end

    local build_dir = vim.fs.joinpath(root, 'build', preset)
    local map = function(keys, fn, desc) vim.keymap.set('n', keys, fn, { buffer = args.buf, desc = 'C++: ' .. desc }) end

    -- `:make` builds; compiler errors land in the quickfix list (]q / [q to jump).
    vim.bo[args.buf].makeprg = 'cmake --build ' .. vim.fn.shellescape(build_dir)

    map('<leader>cb', function()
      vim.cmd 'silent make!'
      vim.cmd 'cwindow' -- opens quickfix only if there are errors
    end, '[B]uild')

    map('<leader>cr', function()
      vim.cmd 'silent make!'
      if vim.v.shell_error ~= 0 then
        vim.cmd 'copen'
        return
      end
      local exe = vim.fs.joinpath(build_dir, vim.fs.basename(root))
      vim.cmd('botright 15split | terminal cd ' .. vim.fn.shellescape(root) .. ' && ' .. vim.fn.shellescape(exe))
    end, 'Build and [R]un')

    map('<leader>ch', '<Cmd>LspClangdSwitchSourceHeader<CR>', 'Switch source/[H]eader')
  end,
})
