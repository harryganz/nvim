-- Helpers shared by the Arduino and clangd LSP configs
local M = {}

-- Return the sketch folder a buffer belongs to, or nil. Following the Arduino
-- rule, a sketch is a folder <dir> that contains <dir>.ino; files in
-- subfolders such as src/ belong to it too.
function M.sketch_root(bufnr)
    return vim.fs.root(bufnr, function(name, path)
        return name == vim.fs.basename(path) .. '.ino'
    end)
end

return M
