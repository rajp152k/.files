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
- **Java project**: use `Space p j j` or `:JavaProject [directory]`. This selects the sources and Maven/Gradle projects that JDTLS imports. The picker includes build roots and the repository's top-level directory for the current file. Use `Space p j a` or `:JavaProject auto` to restore the configured defaults. Manual choices apply to this Neovim session.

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

Other repositories use the nearest Maven, Gradle, or Ant build. Within a Gradle build, Neovim uses the directory containing `settings.gradle` or `settings.gradle.kts` when available. Git is the fallback.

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

1. From the source file, press `Space p j i` (`:LspStatus`). Check the filetype, attached client, root, Java cache, and recent progress. Press `q` to close the status view. An initialized Java client can still be importing or indexing. Reopen the status view to refresh it.
2. If no Java client attaches, check `:Mason` for `jdtls` and run `:checkhealth vim.lsp`. Use `:MasonToolsInstallSync` if a configured server is missing. JDTLS also needs a working Java executable and its launcher dependencies.
3. If the Java root is wrong, press `Space p j j` to choose a root or `Space p j a` to restore the default. If the server has stopped responding, press `Space p j x` (`:LspRestart`) to restart clients attached to the current file.
4. After a POM change, save it and press `Space p j u` (`:JdtUpdateConfig`) from a Java buffer. Use `Space p j U` (`:JdtUpdateConfig!`) to update all imported projects.
5. If imports or navigation still fail, press `Space p j l` (`:JavaLog`) for the Java server log or `Space p j L` (`:LspLog`) for the Neovim protocol/startup log. For missing Maven artifacts, check the named artifact and repository error.

HCM requires Java 25. The configured launcher uses the installed JDK and Mason's Lombok agent. Keep the project JDK aligned with the POMs.

For Android Gradle, make the SDK available through the project's `local.properties` or `ANDROID_HOME`. If the wrapper needs an older JDK than JDTLS uses, launch Neovim with `JDTLS_GRADLE_JAVA_HOME` set to that JDK. For example, with Gradle 7.4 on this Mac:

```sh
JDTLS_GRADLE_JAVA_HOME=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home nvim path/to/MainActivity.java
```

### Android navigation limits

- **Java:** In an AGP 7.3 / SDK 33 project, JDTLS resolved project-local hover, definitions, and references. Hover on `android.app.Activity` worked, but its definition failed with `Missing system library`.
- **Kotlin:** The JetBrains Kotlin LSP resolved cross-file definitions in a Kotlin/JVM Gradle project. In an AGP 7.3 / Kotlin 1.8.22 / SDK 33 project, it reported a successful import but returned no local hover, definitions, or references, and no hover or definition for `Activity`. [Android Gradle Plugin support is experimental](https://kotlinlang.org/docs/kotlin-lsp.html). Use Android Studio when you need Kotlin Android or SDK source navigation on this stack.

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
