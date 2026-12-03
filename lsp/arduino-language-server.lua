-- Arduino sketches: .ino files plus the .h/.cpp files inside a sketch folder.
-- Needs arduino-cli on $PATH and the board's core installed
-- (arduino-cli core install arduino:avr).
return {
    cmd = {
        'arduino-language-server',
        '-cli-config', vim.fn.expand('~/.arduino15/arduino-cli.yaml'),
        '-fqbn', 'arduino:avr:uno', -- default board; change to match the hardware
        '-cli', 'arduino-cli',
        '-clangd', 'clangd',
    },
    filetypes = { 'arduino', 'c', 'cpp' },
    -- Only attach inside a sketch; clangd handles C/C++ everywhere else
    root_dir = function(bufnr, on_dir)
        local root = require('config.arduino').sketch_root(bufnr)
        if root then
            on_dir(root)
        end
    end,
    -- Work around arduino-language-server bugs
    capabilities = {
        textDocument = {
            semanticTokens = vim.NIL,
            -- clangd's insert/replace edits can't be parsed by the server, so
            -- every completion request fails unless they're turned off
            completion = { completionItem = { insertReplaceSupport = false } },
        },
        -- Without this, clangd sends workspace/semanticTokens/refresh, which
        -- the server doesn't implement: it panics and exits
        workspace = { semanticTokens = vim.NIL },
    },
}
