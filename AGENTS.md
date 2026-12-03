# AGENTS.md

Guidance for AI coding agents working in this repository.

## What this is

A personal Neovim configuration written in Lua and stored at `~/.config/nvim`
(`stdpath("config")`). It targets Neovim 0.11+ and uses the built-in
`vim.lsp.config` / `vim.lsp.enable` APIs, so there is **no nvim-lspconfig**.
Plugins are managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

There is no build system, test suite or CI. "Running" the project means
starting `nvim`.

## Layout

```
init.lua                 Entry point; requires the four config modules in order
lua/config/options.lua   vim.opt settings, leader keys (Space), netrw disabled
lua/config/lazy.lua      Bootstraps lazy.nvim and imports every spec in lua/plugins/
lua/config/keymaps.lua   ALL custom keymaps (LSP, Telescope, Trouble, Git, DAP, ...)
lua/config/lsps.lua      Sets shared cmp capabilities, then enables every server in lsp/
lua/plugins/*.lua        One lazy.nvim plugin spec per file (each file returns one table)
lsp/*.lua                One native LSP server config per file (Neovim 0.11 format)
lazy-lock.json           Pinned plugin commits, written by lazy.nvim
README.md                Human-facing overview and keymap table
```

### Load order matters

`init.lua` loads `options` → `lazy` → `keymaps` → `lsps`.

- `options` must run first so `mapleader` is set before any mapping is made.
- `keymaps` runs after lazy setup and calls `require()` on plugin modules
  (`nvim-window`, `nvim-tree.api`, `telescope.builtin`, `trouble`) at load
  time, which forces those plugins to load at startup. A keymap for a plugin
  that is not installed will raise an error on startup.
- `lsps` requires `cmp_nvim_lsp`, so nvim-cmp's dependencies must be installed.

## Conventions

### Adding a plugin

1. Create `lua/plugins/<plugin-name>.lua` returning a single lazy.nvim spec
   (`return { "owner/repo", opts = {}, ... }`). lazy.nvim picks it up
   automatically through `{ import = "plugins" }`.
2. Put the plugin's keymaps in `lua/config/keymaps.lua`, not in the spec
   (the existing convention).
3. Add the plugin to the **Plugins** list in `README.md`, and any new keymaps
   to the **Custom Keymaps** table.
4. `lazy-lock.json` is updated by lazy.nvim (`:Lazy sync` / `:Lazy update`);
   do not hand-edit it.

### Adding a language server

1. Create `lsp/<name>.lua` returning a table with `cmd`, `filetypes`,
   `root_markers` and optional `settings` / `init_options`.
2. That's it: `lua/config/lsps.lua` globs `lsp/*.lua` and calls
   `vim.lsp.enable(<filename without .lua>)` for each file. The **filename is
   the server name**, so pick it carefully.
3. The server binary must be on `$PATH`. It is installed manually or through
   `:Mason`; nothing installs servers automatically (mason is set up with no
   mason-lspconfig integration).
4. Use real Neovim filetype names in `filetypes` (`javascript`, not `js`).

Currently configured servers: arduino-language-server, clangd, cspell-lsp,
dockerls, emmet, gopls, jdtls, ruby-lsp, superhtml,
typescript-language-server, vscode-css-language-server, yaml-language-server.

### Arduino vs clangd

Both `arduino-language-server` and `clangd` list the `c` and `cpp` filetypes,
so each uses a `root_dir` function to decide which buffers it takes.
`lua/config/arduino.lua` provides `sketch_root(bufnr)`, which finds the
enclosing sketch: a folder `<dir>` that contains `<dir>.ino`.
- Inside a sketch (`.ino`, plus its `.h`/`.cpp` files): only
  arduino-language-server attaches, because plain clangd can't resolve
  `Arduino.h` or the board defines.
- Everywhere else: only clangd attaches, rooted at the nearest `Makefile` or
  `.git`.

arduino-language-server needs `arduino-cli` on `$PATH` (Mason doesn't provide
it) and the board's core installed. The default board is set by `-fqbn` in
`lsp/arduino-language-server.lua`.

### Debugging (nvim-dap)

Adapters and configurations live in `lua/plugins/nvim-dap.lua`:
- Go uses `delve` (`dlv` on `$PATH`).
- C/C++ use `gdb -i dap` (needs GDB 14+).

nvim-dap-ui (`lua/plugins/nvim-dap-ui.lua`) opens and closes automatically
through DAP listeners. Debug keymaps (F5/F10/F11/F12, `<leader>b`, ...) are in
`keymaps.lua`.

### Style

- Lua, 4-space indentation, spaces not tabs (matches `options.lua`).
- Short `--` comments explaining intent; give every keymap a `desc`.
- Keep one concern per file; don't consolidate plugin specs into one file.

## Verifying changes

There are no automated tests. To check a change:

```sh
# Start headless and quit; errors in config are printed to stderr
nvim --headless "+qa"

# Check plugin state / health
nvim --headless "+Lazy! sync" "+qa"
nvim "+checkhealth"           # interactive
```

Inside Neovim, `:LspInfo` / `:checkhealth vim.lsp` show which servers attached,
and `:Lazy` shows plugin status.

### Treesitter

nvim-treesitter is on its `main` branch, which is a rewrite of the old
`master` branch. Old-style options (`ensure_installed`, `auto_install`,
`highlight = { enable = true }`) passed to `setup()` are **silently ignored**
there; most online examples still use them, so don't copy those.

`lua/plugins/treesitter.lua` instead:
- calls `require("nvim-treesitter").install({...})` with the parser list
  (edit `ensure_installed` at the top of the file to add languages);
- registers a `FileType` autocmd that runs `vim.treesitter.start()` when a
  parser exists, and installs a missing-but-available parser on first use.

Parsers are compiled into `stdpath("data")/site/parser`, which requires the
`tree-sitter` CLI and a C compiler. The plugin must not be lazy-loaded.

## Don'ts

- Don't add nvim-lspconfig or mason-lspconfig; the config deliberately uses
  Neovim's native LSP setup.
- Don't move keymaps into plugin specs or LSP configs without being asked.
- Don't commit generated state (`lazy-lock.json` changes are fine when plugins
  were intentionally updated).
