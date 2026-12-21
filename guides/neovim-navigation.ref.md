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

## Autolith chat

- Press `Space a n`, choose **Open existing session**, and enter an `@handle` or a channel ID. Paste IDs from `autolith status` as shown. If the channel is already attached, close its other view before retrying. Reopening requires `sbcl` on `PATH`.
- Press `Space a o` to toggle the chat and `Space a a` to add the current selection or file to its context.

## Git hunks

- Press `]h` or `[h` for the next or previous hunk in a tracked file or either Diffview code pane.
- In Markdown, `]c` jumps to the current section heading.

## Workspace and LSP

| Key | Action |
| --- | --- |
| `Space p w` | Choose the file/text search directory (`:Workspace`) |
| `Space p i` | Inspect LSP clients, roots, cache and progress (`:LspStatus`) |
| `Space p x` | Restart clients attached to this file (`:LspRestart`) |
| `Space p l` | Open the LSP log (`:LspLog`) |
| `grd` | Go to definition |
| `grr` | Find references |
| `gri` | Find implementations |
| `grt` | Go to type definition |
| `K` | Show documentation |
| `gO` | Find file symbols |
| `gW` | Find workspace symbols |
| `Ctrl-o` | Return to the previous cursor location |

### Java prefix

Press `Space p j`, then:

| Key | Action |
| --- | --- |
| `j` | Choose the Java import root (`:JavaProject`) |
| `a` | Restore the default Java root (`:JavaProject auto`) |
| `w` | Choose the search directory (`:Workspace`) |
| `i` | Inspect LSP status (`:LspStatus`) |
| `x` | Restart attached language servers (`:LspRestart`) |
| `l` | Open the Java server log (`:JavaLog`) |
| `L` | Open the Neovim LSP log (`:LspLog`) |
| `u` | Update the current Java build configuration (`:JdtUpdateConfig`) |
| `U` | Update all imported Java projects (`:JdtUpdateConfig!`) |
HCM Java files use `HCM/backend` as the default import root, including the shared source libraries. The search directory is separate: select HCM or a service with `Space p w`. Use `:JavaProject auto` to restore the default Java root. Use `:JavaLog` for Java import failures and `:JdtUpdateConfig` after a POM change.

Load these controls in an open Neovim with `:source ~/.config/nvim/lua/lsp-workflow.lua`.

See `~/.config/nvim/doc/java.md` for setup and recovery steps.
