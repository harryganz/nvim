-- Parsers to install up front (no-op for ones already installed)
local ensure_installed = {
    "arduino", "bash", "c", "cpp", "css", "csv", "cue", "diff", "go", "haskell", "helm", "html",
    "java", "javadoc", "javascript", "jsdoc", "json", "kotlin", "liquid", "lua", "luadoc", "make",
    "markdown", "markdown_inline", "nginx", "python", "r", "regex", "ruby", "scala", "scss", "sql",
    "terraform", "toml", "tsv", "typescript", "vim", "vimdoc", "xml", "yaml",
}

-- Start treesitter highlighting for a buffer if a parser is available
local function start(buf, lang)
    if vim.api.nvim_buf_is_valid(buf) and vim.treesitter.language.add(lang) then
        vim.treesitter.start(buf, lang)
    end
end

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        ts.install(ensure_installed)

        local available = {}
        for _, lang in ipairs(ts.get_available()) do
            available[lang] = true
        end

        -- Enable highlighting on every filetype that has a parser, and install
        -- missing parsers on first use (replaces the old `auto_install` option)
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end

                if vim.treesitter.language.add(lang) then
                    start(args.buf, lang)
                elseif available[lang] then
                    ts.install({ lang }):await(function()
                        vim.schedule(function() start(args.buf, lang) end)
                    end)
                end
            end,
        })
    end,
}
