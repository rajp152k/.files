# Neovim navigation reference

## Directory browser

- Press `Space e .` in normal mode to open netrw in a vertical split at the current file's directory.
- In an unnamed or special buffer, use the current working directory.
- Press `Enter` on a file to open it. Press `-` to browse the parent directory.
- Press `Ctrl-h` or `Ctrl-l` to move between windows. Run `:close` to close the browser window.
- Press `Space e c` to open the Neovim configuration.

## Reload settings

- Press `Space e r` to reload `lua/options.lua` and `lua/keymaps.lua` from disk.
- Save your changes before reloading. Restart Neovim after plugin configuration changes.
- In Conjure buffers, press `Space e R` to evaluate the root form.
