# Java and workspace workflow

## Load this in an open Neovim

Run:

```vim
:source ~/.config/nvim/lua/lsp-workflow.lua
:JavaProject auto
```

Run the second command from a Java buffer. It applies the new project root to open Java files. You can also load the configuration by starting a new Neovim.

## Select the scope

There are two scopes:

- **Search directory**: use `Space p w` or `:Workspace [directory]`. File search (`Space s f`) and text search (`Space s g`) use this directory. The picker lists the repository and its build projects. Choose **Enter another directory** for a different path. You can use directory completion after `:Workspace `.
- **Java project**: use `Space p j` or `:JavaProject [directory]`. This selects the sources and Maven/Gradle projects that JDTLS imports. The picker includes build roots and the repository's top-level directory for the current file. Use `:JavaProject auto` to restore the configured defaults. Manual choices apply to this Neovim session.

Changing the search directory does not change an attached language server's root. Use `Space p i` to see both values. Java project changes restart the affected Java clients and attach the open Java files again.

### HCM

For files under `~/source/work/nil/clients/eGov/HCM/backend`, the default Java project is **HCM/backend**. This imports the services and the shared libraries together. It excludes `target`, `node_modules`, `.git`, and the `verification` fixture directories from Java project discovery.

For search across HCM, run:

```vim
:Workspace ~/source/work/nil/clients/eGov/HCM
```

For search within the backend, run:

```vim
:Workspace ~/source/work/nil/clients/eGov/HCM/backend
```

HCM has no root POM. Its build reactor is `build/ci/pom.xml`. Import `backend` for source navigation; the full repository also contains large migration archives with duplicate historical projects. Select an individual service with `:JavaProject .../backend/project` when you want a smaller Java scope.

Other repositories use the nearest Maven, Gradle, or Ant build root, with the Git root as a fallback.

## Navigate

Put the cursor on a symbol, then use:

| Key | Action |
| --- | --- |
| `grd` | Definition |
| `grr` | References |
| `gri` | Implementations |
| `grt` | Type definition |
| `K` | Documentation |
| `gO` | Symbols in this file |
| `gW` | Symbols in the Java workspace |
| `Ctrl-o` | Previous cursor location |
| `Space s d` | Diagnostics |

The navigation keys are shared across languages and become available when the language server attaches. Use `Enter` to select a Telescope result and `Esc` to close the picker. Java dependency definitions can open read-only source or decompiled class buffers through nvim-jdtls.

## Inspect and recover

1. Run `:LspStatus` (`Space p i`) from the source file. Check the filetype, attached client, root, Java cache, and recent progress. Press `q` to close the status view. An initialized Java client can still be importing or indexing. Reopen the status view to refresh it.
2. If no Java client attaches, check `:Mason` for `jdtls` and run `:checkhealth vim.lsp`. Use `:MasonToolsInstallSync` if a configured server is missing. JDTLS also needs a working Java executable and its launcher dependencies.
3. If the Java root is wrong, use `:JavaProject` or `:JavaProject auto`. If the root is correct but the server has stopped responding, run `:LspRestart` (`Space p x`). This restarts clients attached to the current file; it does not stop clients for unrelated projects.
4. After a POM change, save it and run `:JdtUpdateConfig` from a Java buffer. Use `:JdtUpdateConfig!` to update all imported projects.
5. If imports or navigation still fail, open `:JavaLog` for this Java project's server log. Use `:LspLog` (`Space p l`) for the Neovim protocol/startup log. A missing Maven artifact is a dependency problem; restarting the server does not supply it. Read the named artifact and repository error before changing the build or installing dependencies.

HCM requires Java 25. The configured launcher uses the installed JDK and Mason's Lombok agent. Keep the project JDK aligned with the POMs.

Each canonical Java root has a path-hashed index under `stdpath('cache')/jdtls/projects`. On macOS, concurrent editors reserve separate index slots with `shlock`. The `lockf` process holds a lock for the JVM lifetime. Finished editors' slots are reused. On systems without these tools, each editor uses a session-specific index directory. The old basename-only HCM index is not deleted or reused by this setup.

## Configuration

- `lua/custom/java.lua`: Java roots, index directories, Lombok, and `JavaProject` / `JavaLog`.
- `lua/custom/workspace.lua`: search directory selection, LSP status, restart, and log commands.
- `lua/kickstart/plugins/lspconfig.lua`: Mason packages, Java extensions, and native server activation.
- `lua/lsp-workflow.lua`: load the Java/workspace controls in an existing Neovim without repeating other plugin setup.

Run the local checks from the configuration directory:

```sh
nvim --headless -u NONE -l tests/java-project.lua
nvim --headless -u NONE -l tests/workspace.lua
```
