return {
    cmd = { 'clangd' },
    filetypes = { 'c', 'cpp' },
    -- Skip Arduino sketches (arduino-language-server handles those); otherwise
    -- use the nearest Makefile or .git, falling back to the file's folder
    root_dir = function(bufnr, on_dir)
        if require('config.arduino').sketch_root(bufnr) then
            return
        end
        local fname = vim.api.nvim_buf_get_name(bufnr)
        on_dir(vim.fs.root(bufnr, { 'Makefile', '.git' }) or vim.fs.dirname(fname))
    end,
}
