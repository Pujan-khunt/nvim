# Neovim

A personal Lua configuration for editing, navigating, reviewing, and debugging code in the terminal. Built around Neovim's native LSP client, with Oil for files, Telescope for search, Blink for completion, and DAP for debugging.

The setup includes project-aware TypeScript 5/6/7 support, dedicated Java integration, Go test debugging, Git diff and history views, Markdown rendering, and a transparent Kanagawa theme.

**Leader is `Space`.** Start with `Space e` for files, `Space fd` to find a file, `Space lg` to search text, and `Space ?` to inspect buffer-local mappings.

For the reorganized setup, start with the [architecture guide](docs/architecture.md), then use the [plugin-by-plugin review](docs/plugin-review.md) to decide what to improve or eliminate. The [dated version audit](docs/versions.md) records the selected stable releases, required branch exceptions, and independent tool versions.

## Contents

- [Setup](#setup)
- [Configuration layout](#configuration-layout)
- [Daily workflow](#daily-workflow)
- [Keybindings](#keybindings)
- [Languages and LSP](#languages-and-lsp)
- [Completion and pairs](#completion-and-pairs)
- [Formatting and syntax](#formatting-and-syntax)
- [Debugging](#debugging)
- [Plugin map](#plugin-map)
- [Maintenance and troubleshooting](#maintenance-and-troubleshooting)
- [Configuration details to know](#configuration-details-to-know)

## Setup

### Requirements

The configuration is used with **Neovim 0.12.4** and targets **Neovim 0.12+ with LuaJIT**. It uses the rewritten `nvim-treesitter` **`main`** branch and the native `vim.lsp.config()` / `vim.lsp.enable()` APIs.

| Dependency | Used for |
| --- | --- |
| Git | Bootstrapping lazy.nvim, installing plugins, and Git integrations |
| C compiler and `make` | Compiling parsers and the Telescope FZF dependency |
| `curl` and `tar` | Downloading and extracting parser resources |
| `tree-sitter` CLI, version 0.26.1 or newer | Parser installation; use a system package manager or the CLI's supported installation methods rather than npm |
| Node.js, npm, and `npx` | Node-based language servers, the JavaScript debug adapter, and the Markdown preview build |
| `rg` / ripgrep | Telescope live grep |
| A terminal with true color | Theme and highlighting |

The parser prerequisites come from the [locked Tree-sitter revision](https://github.com/nvim-treesitter/nvim-treesitter/blob/29212d826054bb2948fa9d3a99eca9bf6a050eb2/README.md#requirements).

Install these according to the workflows you use:

| Optional dependency | When it is needed |
| --- | --- |
| A Nerd Font | File icons, completion icons, and statusline glyphs |
| `fd` | An additional file-finding backend for Telescope |
| A working clipboard provider | The `+` register used by the clipboard mappings |
| `stylua` | Lua formatting |
| `prettier` | HTML formatting |
| Go and Delve (`dlv`) | Go development and debugging |
| JDK 21 | The configured Java language server runtime |
| Python tooling | Optional PyLSP support and packages required by Python projects |
| A browser | External Markdown preview |
| Project-local `tsx` | The two TypeScript launch profiles in DAP |

Blink is configured to **require its Rust fuzzy matcher**. It can download a matching prebuilt library on supported systems; building it yourself requires a Rust toolchain. It will not silently switch to the Lua matcher with the current settings. See the [locked Blink documentation](https://github.com/saghen/blink.cmp/blob/78336bc89ee5365633bcf754d93df01678b5c08f/doc/blink-cmp.txt).

### Install

Clone into an unused Neovim configuration directory. If you already have a configuration, move it aside first.

```bash
git clone https://github.com/Pujan-khunt/nvim.git ~/.config/nvim
nvim
```

On first launch:

1. **lazy.nvim bootstraps itself** and installs the plugin specifications under `lua/plugins/`.
2. **Mason requests the configured language servers.** Open `:Mason` to check installation progress and failures.
3. **Tree-sitter installs the configured parsers** after Lazy setup. Additional filetypes can request their parsers when opened.
4. Plugin builds run where configured: Telescope's native dependency uses `make`; Markdown Preview runs `npm install` in its application directory.

Allow downloads and builds to finish, then restart Neovim. For Java, check the [runtime paths](#java) before opening a project. For debugging, see the [adapter installation note](#adapter-installation).

### Check the installation

```vim
:Lazy
:Mason
:checkhealth
:checkhealth vim.lsp
:checkhealth nvim-treesitter
:ConformInfo
```

Language servers and debug adapters have their own runtime requirements. Installing a package through Mason does not install every language toolchain or project dependency.

## Configuration layout

```text
.
├── init.lua                     # Explicit startup order
├── lazy-lock.json                # Exact plugin revisions
├── .stylua.toml                  # Consistent two-space Lua formatting
├── docs/
│   ├── architecture.md           # How to read and extend the config
│   ├── plugin-review.md          # Every plugin: current use, experiments, decisions
│   └── versions.md               # Dated upstream/version audit
├── lua/
│   ├── config/                   # Editor defaults and named behavior helpers
│   │   ├── lsp/                  # Attachment, TypeScript selection, Java setup
│   │   ├── dap/node.lua          # Node/JS/TS debug profiles
│   │   └── treesitter.lua        # Parser installation and startup behavior
│   └── plugins/                  # Installation/options grouped by workflow
│       ├── completion/           # Blink
│       ├── debugging/            # DAP, adapters, UI, Go
│       ├── editor/               # Formatting, syntax, pairs, tags, Flash
│       ├── git/                  # Signs, repository operations, reviews, Oil colors
│       ├── languages/            # Server installer, Lua, Java plugins
│       ├── navigation/           # Files, search, diagnostics/results
│       ├── ui/                   # Theme, status, prompts, feedback, key hints
│       ├── terminal.lua
│       └── markdown.lua
└── after/
    ├── lsp/                      # Lua and optional Python server overrides
    └── ftplugin/                 # Per-buffer entries: C/C++ indentation, Java setup
```

`init.lua` loads **options → global keymaps → editor autocommands → plugins → LSP**, then applies Kanagawa. Plugin categories are explicitly imported in `config/lazy.lua`. Shared LSP mappings live in `config/lsp/attach.lua`; Java setup runs through its filetype entry point for every Java buffer.

Most plugins without a loading trigger start normally. Others load on commands, keys, filetypes, or events. Each specification begins with a short explanation of its purpose; substantial executable behavior has a named helper under `config/`.

### Editing defaults

- Two-space indentation with spaces; Java, C, and C++ buffers use four spaces.
- Absolute and relative line numbers, with a two-column sign gutter.
- Case-insensitive search until the pattern contains a capital letter.
- Live substitution preview in the current window.
- New horizontal splits below; new vertical splits to the right.
- Rounded floating-window borders and true color.
- Persistent undo under `stdpath("data") .. "/undo"`; swap files are disabled.
- Folds start open with fold level 99.
- Yanked text is highlighted, and missing parent directories are created when a file is saved.

## Daily workflow

| Task | Entry point |
| --- | --- |
| Browse or reorganize files | `Space e`, edit the Oil buffer, then `:w` |
| Find a file | `Space fd` |
| Search project text | `Space lg` |
| Resume the previous search | `Space fr` |
| Inspect a symbol | `K`, `gd`, `gr`, or `Space rn` in an LSP buffer |
| Review diagnostics | `Space xx` or `Space xX` |
| Review Git changes | `Space g` for Fugitive; `Space da` for Diffview |
| Open a shell | `Ctrl-\` |
| Debug | `Space b` for a breakpoint, then `F5` |
| Read Markdown | Open the file; use `:MarkdownPreview` for a browser preview |
| Practice LeetCode | `Space lc` or `:Leet`; dedicated session: `nvim leetcode.nvim` |

File search, text search, and the supplied debug profiles use the working directory or workspace. Starting with `cd /path/to/project && nvim` keeps these workflows predictable, especially for Java.

## LeetCode

Open the LeetCode client with `Space lc` or `:Leet`, including from an existing editing session.
For a dedicated session, run `nvim leetcode.nvim`. The default language is C++, and the problem
picker uses Telescope. The existing HTML Tree-sitter parser formats question descriptions.

Sign in on the LeetCode website, then follow the plugin's cookie prompt. Copy the `Cookie`
request header from your browser's developer tools, not the `Set-Cookie` response header.
Enter it only in the plugin's prompt; do not put it in this configuration or Git.

| Command | Action |
| --- | --- |
| `:Leet list` | Browse available problems |
| `:Leet daily` | Open the daily problem |
| `:Leet lang` | Change the solution language |
| `:Leet run` | Run the solution against example/custom testcases on LeetCode |
| `:Leet submit` | Submit to LeetCode's judge |
| `:Leet cookie update` | Replace an expired session cookie |
| `:Leet exit` | Leave the client and return to editing |

Problem browsing and judging depend on LeetCode access. Login, problem fetching, runs, and
submissions need to be verified with your own session after installation.

## Keybindings

Notation: **N** = Normal, **V** = Visual selection, **I** = Insert, **T** = Terminal, **O** = Operator-pending, **C** = command line. `Space` below means `<leader>`. Some mappings are buffer-local and appear only after the relevant integration attaches.

### Editor and windows

| Key | Mode | Action |
| --- | --- | --- |
| `Space e` | N | Open Oil |
| `Space ll` | N | Open Lazy |
| `Space lm` | N | Open Mason |
| `Space ?` | N | Show buffer-local mappings with Which-key |
| `Space q` | N, V | Close the current window |
| `Ctrl-q` | N | Quit everything **without saving** (`:qa!`) |
| `Space v` / `Space h` | N | Create a vertical / horizontal split |
| `Ctrl-h` | N, T | Move to the left window; buffer-local maps may override this |
| `Ctrl-l` | T | Move to the right window |
| `Ctrl-j` / `Ctrl-k` | N, V | Scroll down / up by half a screen and center the cursor |
| `H` / `L` | N, V | Close / open the fold under the cursor |
| `[t` / `]t` | N, V | Previous / next tab |
| `Space tc` | N | Close the current tab |
| `Ctrl-n` / `Ctrl-p` | N | Next / previous quickfix entry |
| `Ctrl-y` | N | Toggle the quickfix window |
| `Space dl` | N | Run `:checkhealth vim.lsp` |
| `Esc` | N | Clear search highlighting |

Normal-mode `Ctrl-l` is also declared as “move right” in the global keymap file, but Diffview assigns that same key globally. See [mapping overlaps](#mapping-overlaps).

### Editing and clipboard

| Key | Mode | Action |
| --- | --- | --- |
| `J` / `K` | V | Move the selection down / up and reindent |
| `>` / `<` | V | Indent and keep the selection |
| `Space y` | V | Copy to the system clipboard (`"+y`) |
| `Space d` | V | Cut to the system clipboard (`"+d`) |
| `Space p` | N, V | Paste from the system clipboard (`"+p`) |
| `U` | N | Redo |
| `m` | N | Substitute the character under the cursor and enter Insert mode |
| `'` | N | Start a forward `/` search |
| `*` | N | Search the word under the cursor, then return to its current occurrence |

These intentionally replace several standard Vim bindings, including Normal-mode `m`, `'`, `U`, `H`, and `L`.

### Telescope

| Key | Mode | Action |
| --- | --- | --- |
| `Space fd` | N | Find files in the working directory, including hidden files and following symlinks |
| `Space fo` | N | Find files under the installed Lazy plugin directory |
| `Space lg` | N | Live grep in the working directory |
| `Space fr` | N | Resume the previous picker |
| `Space fh` | N | Search English help tags in an Ivy layout |
| `Space ds` | N | Search dynamic workspace symbols |
| `Ctrl-j` / `Ctrl-k` | Picker I | Next / previous result |
| `Ctrl-l` | Picker I | Open the selected result |
| `Ctrl-v` / `Ctrl-h` | Picker I | Open in a vertical / horizontal split |
| `Ctrl-o` | Picker I | Close the picker |

Configured ignore patterns filter paths matching `.env`, root-level `node_modules/`, `.git/`, and `.class`. File-finder and ripgrep ignore rules still apply; showing hidden files does not mean all ignored files are included.

### Oil

Oil treats a directory as an editable buffer: rename a line to rename a file, add a line to create one, or delete a line to remove one. **Save with `:w` to apply filesystem changes.** Icons, file sizes, and Git status colors are enabled; external changes are watched. Simple edits skip the confirmation dialog, and deletion uses the trash.

| Key | Mode | Action |
| --- | --- | --- |
| `l` / `Enter` | Oil N | Open the selected entry |
| `h` | Oil N | Go to the parent directory |
| `Ctrl-v` / `Ctrl-h` | Oil | Open in a vertical / horizontal split |
| `g.` | Oil N | Toggle hidden files; retained Oil default |
| `g?` | Oil N | Show Oil's mappings; retained Oil default |
| `Ctrl-l` | Oil N | Refresh the directory; retained Oil default |

### Flash navigation

Flash currently uses its default search and label behavior. The old top-level fuzzy/incremental/rainbow overrides were ineffective and have been removed; the [plugin review](docs/plugin-review.md#flashnvim) explains the correctly nested settings to try deliberately.

| Key | Mode | Action |
| --- | --- | --- |
| `s` | N, V, O | Jump with Flash labels |
| `S` | N, V, O | Select a Tree-sitter node with Flash |
| `r` | O | Remote Flash operation |
| `R` | V, O | Tree-sitter search |
| `Ctrl-s` | C | Toggle Flash search |

### LSP and diagnostics

The following are installed on `LspAttach` by `config/lsp/attach.lua`. Inlay hints are enabled when a client attaches; available hints and code actions depend on the server.

| Key | Mode | Action |
| --- | --- | --- |
| `gd` / `gD` | N | Definition / declaration |
| `go` | N | Type definition |
| `gi` / `gr` | N | Implementations / references through Telescope |
| `K` / `M` | N | Hover documentation / signature help |
| `Space rn` | N | Rename a symbol |
| `Space ca` | N, V | Code actions |
| `Space ws` | N | Dynamic workspace symbols |
| `Space th` | N | Toggle inlay hints for this buffer |
| `Space tl` | N | Toggle code lenses for this buffer |
| `Space of` | N | Floating diagnostic details |
| `Space ol` | N | Populate the location list with diagnostics |

Diagnostics use virtual text and custom gutter signs, sort by severity, and do not refresh while you are in Insert mode. Diagnostic floats show their source. JDTLS semantic tokens are disabled by the attach callback; `gopls` is detached from Fugitive's virtual buffers.

| Trouble key | Mode | View |
| --- | --- | --- |
| `Space xx` | N | All available diagnostics |
| `Space xX` | N | Current-buffer diagnostics |
| `Space cs` | N | Symbols, without moving focus |
| `Space cl` | N | LSP results in a right-hand window; overlaps the global code-lens key |
| `Space xL` | N | Location list |
| `Space xQ` | N | Quickfix list |

The global `Space cl` mapping also runs code lenses in Visual mode. Use `:lua vim.lsp.codelens.run()` to invoke that action explicitly when the Normal-mode Trouble mapping is active.

### Git

| Key | Mode | Action |
| --- | --- | --- |
| `Space g` | N, V | Open Fugitive's Git interface |
| `Space hg` | N, V | Open the Gitsigns command entry point |
| `=` | N | Preview the current hunk inline |
| `]h` / `[h` | N | Next / previous hunk, center the cursor, and preview it |
| `Space da` | N | Toggle the default Diffview changes view |
| `Space dx` | N | Close Diffview |
| `Space fj` | N | Open repository file history |
| `Space fk` | N | Open history for the current on-disk file |
| `Ctrl-l` | N | Toggle Diffview's file panel; registered globally |
| `Ctrl-n` / `Ctrl-p` | Diffview N | Select the next / previous file |

The default `:DiffviewOpen` compares the working tree with the index and exposes staged and unstaged entries. For an explicit staged comparison, use `:DiffviewOpen --cached`.

### Terminal

`Ctrl-\` toggles a floating terminal from Normal or Terminal mode. Toggleterm follows working-directory changes and enables its winbar. Use the standard `Ctrl-\`, then `Ctrl-n` sequence to leave Terminal mode while keeping the terminal open.

The configuration also declares Terminal-mode `Ctrl-j` / `Ctrl-k` with the same scrolling sequences used in Normal mode. They do not explicitly leave Terminal mode, so do not assume they behave like editor scrolling inside every terminal application.

## Languages and LSP

[Mason](https://github.com/mason-org/mason.nvim) installs language-server packages, [mason-lspconfig](https://github.com/mason-org/mason-lspconfig.nvim) connects them to [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig), and Neovim runs the clients.

### Requested language servers

These entries are in `ensure_installed`:

| Language / files | LSP configuration | Startup |
| --- | --- | --- |
| Astro | `astro` | Mason automatic enablement |
| JavaScript, JSX, TypeScript, TSX | `ts_ls` | Explicit enablement with version selection |
| Dockerfiles | `dockerls` | Mason automatic enablement |
| Go | `gopls` | Mason automatic enablement |
| Lua | `lua_ls` | Explicit enablement |
| YAML | `yamlls` | Mason automatic enablement |
| Java | `jdtls` | Dedicated Java filetype setup |
| Protocol Buffers | `buf_ls` | Mason automatic enablement |
| Tailwind CSS projects | `tailwindcss` | Mason automatic enablement |
| C / C++ | `clangd` | Mason automatic enablement |
| JSON | `jsonls` | Mason automatic enablement |

Automatic enablement excludes `lua_ls`, `jdtls`, `ts_ls`, and `tsc`, because this configuration starts those explicitly. Other supported servers already installed through Mason may also be automatically enabled, even if they are not in this table. The list above requests installations; it is not an allowlist.

### TypeScript 5, 6, and 7

[`lua/config/lsp/typescript.lua`](lua/config/lsp/typescript.lua) chooses a server for each workspace:

```mermaid
flowchart TD
    A[Open a JS or TS buffer] --> B[Resolve workspace and exclude Deno]
    B --> C{Local tsc reports version 7 or newer?}
    C -->|Yes| D[tsc --lsp --stdio]
    C -->|No| E[ts_ls / typescript-language-server]
```

- **TypeScript 7+** uses the workspace's exact `node_modules/.bin/tsc` executable. No global compiler or additional native-preview package is needed.
- **Older TypeScript, or an unavailable local compiler**, uses the legacy `ts_ls` configuration and its normal TypeScript resolution.
- Both configurations share lspconfig's workspace discovery and Deno exclusions. Lockfiles take priority over the Git-root fallback; the working directory is used when no project root is found.
- The local compiler version probe has a timeout and is cached per workspace for the session. A global TypeScript installation is never used to select the native server.
- Only one of these two TypeScript servers is allowed to attach to a given buffer. A separate server such as Tailwind can still attach alongside it.

**Restart Neovim after installing or upgrading a project's TypeScript dependency.** The server choice is cached, including failed probes.

### Lua

`lua_ls` uses LuaJIT settings, enables hints, disables telemetry, and disables third-party workspace prompts. LazyDev adds Neovim-oriented Lua tooling and integrates with Blink. Server overrides live in [`after/lsp/lua_ls.lua`](after/lsp/lua_ls.lua).

### Python

[`after/lsp/pylsp.lua`](after/lsp/pylsp.lua) provides an **optional** PyLSP override. Its root markers are `.venv` and `requirements.txt`; when the workspace has `.venv/`, it configures Jedi to use that environment. Hover and signature-help plugins are enabled.

PyLSP is **not** in `ensure_installed` and is not explicitly enabled. To use the override, install `python-lsp-server` through `:Mason` and reopen the buffer or restart Neovim so Mason's automatic enablement can apply.

### Java

[`after/ftplugin/java.lua`](after/ftplugin/java.lua) calls [`config/lsp/java.lua`](lua/config/lsp/java.lua) to start or attach JDTLS through `nvim-jdtls`. This owns Java startup, so Mason's generic JDTLS auto-start is excluded. The upstream [JDTLS integration guide](https://github.com/mfussenegger/nvim-jdtls/blob/6e9d953f0b82bccdb834cfde0e893f3119c22592/README.md#configuration) explains the separate runtime and project-workspace requirements.

The current setup is Linux-specific:

| Setting | Configured value |
| --- | --- |
| JVM executable | `/usr/lib/jvm/java-21-openjdk-amd64/bin/java` |
| Default project runtime | `JavaSE-21` at `/usr/lib/jvm/java-21-openjdk-amd64` |
| JDTLS platform configuration | Mason package's `config_linux` directory |
| JVM maximum heap | `-Xmx1g` |
| Workspace cache | `~/.local/share/nvim/jdtls-workspace/<working-directory-name>` |
| Root markers | `pom.xml`, `.git`, `mvnw`, `gradlew`, `build.gradle` |
| Formatter profile | `TabsProfile` from `~/.config/jdtls/java-tabs.xml` |

Open Java projects from their root directory. The workspace-cache name is derived from the **current working directory's basename**, not a hash of the resolved project root; different projects with the same basename can share that cache path.

The external `java-tabs.xml` file is not supplied by this repository. The bundled `lua/config/eclipse-formatter.xml` defines **`GoogleStyle`**, and is **not selected** by the current Java setup. To use it, change both the formatter URL and profile name in the Java setup helper.

Java settings request source downloads, signature help, generated comments, code lenses, and import organization on save. Wildcard-import thresholds are set to 9999. The Java helper also loads Mason's Java debug and test bundles and enables automatic hot-code replacement through DAP.

| Java key | Mode | Action |
| --- | --- | --- |
| `Space jv` | N | Extract variable |
| `Space jc` | N | Extract constant |
| `Space jm` | V | Extract method |
| `Space jj` | N | Extended symbols, including inherited symbols |
| `Space jtc` | N | Run/debug the test class through JDTLS |
| `Space jtm` | N | Run/debug the nearest test method through JDTLS |

Java debugging and test discovery require the bundles to load successfully; installing the packages alone does not verify that integration.

## Completion and pairs

[Blink](https://github.com/saghen/blink.cmp) provides completion menus, ghost text, automatic brackets, and signature help. Completion documentation opens automatically after a 500 ms delay. The first item is preselected, but it is not inserted automatically.

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-j` | I | Show completion or select the next item |
| `Ctrl-k` | I | Show completion or select the previous item |
| `Ctrl-l` | I | Accept the selected item, or jump forward through snippet placeholders |
| `Ctrl-h` | I | Jump backward through snippet placeholders |
| `Ctrl-p` | I | Show or hide signature help |
| `Ctrl-u` / `Ctrl-d` | I | Scroll completion documentation up / down |

The keymap preset is **`none`**. The table above reflects the explicitly configured mappings.

Blink options now have a single owner: [`completion/blink.lua`](lua/plugins/completion/blink.lua). Its explicit sources are `lazydev`, `lsp`, `path`, `snippets`, and `buffer`, preserving the previous effective merged configuration. LazyDev has a score offset of 100. No external snippet collection is declared; the snippets source uses Neovim's built-in snippet support. The old, overridden comment-only source function and inactive commented implementation have been removed.

[Ultimate Autopair](https://github.com/altermo/ultimate-autopair.nvim) handles paired characters and declares `Ctrl-l` / `Ctrl-h` for forward / reverse fast-warp in Insert and command-line modes. Those Insert keys overlap Blink's mappings. Its `enabled` predicate checks the current buffer name during plugin-spec resolution; this is not a per-buffer Oil exclusion.

[nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) supplies automatic closing and renaming of markup tags.

## Formatting and syntax

### Formatting on save

[Conform](https://github.com/stevearc/conform.nvim) runs **asynchronously after saving**. It uses the first available configured formatter, with an LSP formatter as the fallback when no external formatter is available.

| Filetype | Explicit external formatter |
| --- | --- |
| Lua | `stylua` |
| HTML | `prettier` |
| Other filetypes | No explicit external formatter; use LSP fallback when supported |

There is no global Prettier assignment for JavaScript or TypeScript and no custom format keybinding. The binaries above are not automatically requested from Mason. `:ConformInfo` shows what is available and why a formatter may not run.

Lualine displays available external formatter names when Conform reports them. An LSP-only fallback may still format a buffer without adding an external formatter name to that component.

### Tree-sitter

The `main`-branch configuration explicitly starts highlighting, sets Tree-sitter indentation, and enables expression-based folds after a parser starts successfully. Initial parser installation runs with one job; buffer-driven installation is also requested for encountered filetypes.

The configured startup parser set, with the duplicate Bash entry omitted here, is:

```text
astro       bash          comment       css          diff
git_config  git_rebase    gitcommit     gitignore    go
html        javascript    javadoc       json         latex
lua         luadoc        make          markdown     markdown_inline
python      query         regex         svelte       toml
tsx         typescript    vim           vimdoc
```

This parser list is independent of the LSP list: a parser provides syntax features, not language-server installation. Missing parsers may be requested on `FileType`; languages that fail to start a parser are skipped for the rest of the session. After fixing or installing such a parser, restart Neovim.

## Debugging

[nvim-dap](https://github.com/mfussenegger/nvim-dap) is paired with [DAP UI](https://github.com/rcarriga/nvim-dap-ui). The UI opens before launching or attaching and closes when the session exits or terminates. Breakpoint, conditional-breakpoint, and stopped-line signs are customized. DAP follows a locked `master` revision because release 0.10.0 fails to reuse integrated terminals on this Neovim version; see the [compatibility follow-up](docs/versions.md#2026-10-29-c-debugging-follow-up).

| Key | Mode | Action |
| --- | --- | --- |
| `F5` | N | Start / continue |
| `F10` | N | Step over |
| `F11` | N | Step into |
| `F12` | N | Step out |
| `Space b` | N | Toggle a breakpoint |
| `Space B` | N | Set a conditional breakpoint |
| `Space duc` | N | Stop the debug session and close the UI |

`:DapTerminate` and `:lua require("dap").terminate()` remain available for scripted use.

### Adapter installation

The Mason DAP bridge now uses its adapter identifiers consistently:

| Bridge identifier | Mason package |
| --- | --- |
| `codelldb` | `codelldb` |
| `delve` | `delve` |
| `javadbg` | `java-debug-adapter` |
| `javatest` | `java-test` |
| `js` | `js-debug-adapter` |

The prior mixed package/identifier list has been corrected, and the bridge explicitly depends on Mason. Check or install the actual packages through Mason:

```vim
:MasonInstall codelldb delve js-debug-adapter java-debug-adapter java-test
```

Adapter installation and language-specific configuration are separate: C++ profiles live in [`config/dap/cpp.lua`](lua/config/dap/cpp.lua), Node profiles in [`config/dap/node.lua`](lua/config/dap/node.lua), while JDTLS registers Java integration when it attaches.

### Single-file C++ / DSA

Open a `.cpp` file containing `main()`, set a breakpoint with `Space b`, and press `F5`.
The debugger saves the current buffer and builds that file with
`g++ -std=c++17 -g -O0 -fno-omit-frame-pointer -Wall -Wextra`. Compilation runs asynchronously;
failures open quickfix and cancel the launch. No build system or `launch.json` is needed.
Each source path gets its own binary under Neovim's cache directory (`cpp-debug/`), so files
with the same name in different directories do not share a binary. Debugging uses the source
file's directory as its working directory, even after cphelper changes the editor's directory.

Use `F10` to step over, `F11` to step into, `F12` to step out, and `F5` to continue.
Inspect local variables and watches in DAP UI. The C++ profile uses CodeLLDB's native expression evaluator, so watches such as `*it` work on STL iterators. Use `:DapTerminate` to stop a session.

For `cin` input, move to the program's terminal split and press `i` to type or paste input.
Use `Ctrl-\\ Ctrl-n` to return to Normal mode. The debug REPL is for debugger commands,
not program input. Alternatively, supply a testcase file:

```vim
:CppDebug input.txt
:CppDebug testcases/input1
```

Relative input paths are resolved from the C++ source directory; stdout/stderr remain in
the terminal. `:CppDebug` without an argument behaves like starting with `F5`.
The system needs `g++`; Mason installs CodeLLDB. A bare LeetCode `class Solution` snippet
also needs a local `main()` harness before it can be compiled as a standalone program.

### Node.js, JavaScript, and TypeScript

All four JavaScript/TypeScript filetypes share the same `pwa-node` profiles. The adapter is launched with `node` from Mason's `js-debug-adapter/js-debug/src/dapDebugServer.js`.

| Profile | Behavior |
| --- | --- |
| `Attach to Node (127.0.0.1:9229)` | Attach to a local Node inspector on port 9229 |
| `Attach to Node process (pick PID)` | Select a Node process using DAP's process picker |
| `Launch Iny App (src/index.ts via tsx)` | Run `<workspace>/src/index.ts` with `npx tsx --env-file=.env` |
| `Launch Current File (tsx)` | Run the current file with the same `tsx` and `.env` arguments |

The two launch profiles expect `tsx` and `.env` to exist in the project workflow. The Iny entry point is a project-specific default, not a general project-entry detector.

For an inspector attachment:

```bash
node --inspect-brk=127.0.0.1:9229 path/to/app.js
```

Open a source file, set a breakpoint with `Space b`, press `F5`, and select the port-9229 attachment profile. Source maps are enabled; Node internals and `node_modules` are skipped. Both attach profiles request continuing execution after attachment.

### Go

Opening a Go file loads [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) with its default setup. Ensure Go and `dlv` are available.

| Key | Mode | Action |
| --- | --- | --- |
| `Space dgt` | N | Debug the nearest Go test |
| `Space dgl` | N | Debug the last Go test |

These mappings are created when the Go plugin loads; they are not declared buffer-local. Java debugging is configured separately by JDTLS; see [Java](#java).

## Plugin map

The links below identify the actual plugins in the specifications, including supporting dependencies. Settings live under [`lua/plugins/`](lua/plugins/).

| Area | Plugins | Role in this configuration |
| --- | --- | --- |
| Plugin management | [lazy.nvim](https://github.com/folke/lazy.nvim) | Bootstrap, plugin discovery, builds, lockfile, and update UI |
| Language servers | [mason.nvim](https://github.com/mason-org/mason.nvim), [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim), [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Server installation and native LSP configurations |
| Lua development | [lazydev.nvim](https://github.com/folke/lazydev.nvim) | Neovim Lua tooling and completion source |
| Java | [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls) | JDTLS lifecycle, refactoring, tests, and Java DAP integration |
| Completion | [blink.cmp](https://github.com/saghen/blink.cmp) | Completion, signatures, documentation, and ghost text |
| Formatting | [conform.nvim](https://github.com/stevearc/conform.nvim) | Asynchronous formatting after save with LSP fallback |
| Syntax | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Parsers, highlighting, indentation, and folds |
| Pairs and tags | [ultimate-autopair.nvim](https://github.com/altermo/ultimate-autopair.nvim), [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | Paired characters and markup tags |
| Search | [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim), [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim), [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | Pickers, native sorter dependency, and shared Lua utilities |
| Files | [oil.nvim](https://github.com/stevearc/oil.nvim), [oil-git.nvim](https://github.com/benomahony/oil-git.nvim) | Editable directories with Git status colors |
| Navigation | [flash.nvim](https://github.com/folke/flash.nvim) | Label-based jumps and Tree-sitter selections |
| Diagnostics | [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics, symbols, LSP results, and list views |
| Git | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim), [vim-fugitive](https://github.com/tpope/vim-fugitive), [diffview.nvim](https://github.com/sindrets/diffview.nvim) | Hunk previews, Git commands, diff views, and history |
| Debugging | [nvim-dap](https://github.com/mfussenegger/nvim-dap), [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui), [nvim-nio](https://github.com/nvim-neotest/nvim-nio), [mason-nvim-dap.nvim](https://github.com/jay-babu/mason-nvim-dap.nvim), [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | Debug client, UI, supporting async library, adapters, and Go tests |
| Terminal | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | Floating shell |
| Markdown | [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim), [markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim) | In-buffer rendering and external browser preview |
| UI prompts | [snacks.nvim](https://github.com/folke/snacks.nvim) | Ivy-layout selection pickers and input prompts through `vim.ui.select` / `vim.ui.input` |
| Theme and status | [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim), [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim), [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | Transparent theme, global statusline, and icons |
| Feedback and help | [nvim-notify](https://github.com/rcarriga/nvim-notify), [fidget.nvim](https://github.com/j-hui/fidget.nvim), [which-key.nvim](https://github.com/folke/which-key.nvim) | Compact notifications, progress feedback, and mapping discovery |

Kanagawa uses transparent backgrounds, including several floating-window groups, while Lazy and Mason retain darker backgrounds. Lualine shows mode, Git branch and diff, diagnostics, relative file path, formatter names, encoding, filetype, progress, and cursor location. Notifications use a compact renderer with a two-second timeout. Which-key uses its modern preset and filters out mappings without descriptions.

Snacks is configured for pickers and input prompts; other Snacks features such as a dashboard are not enabled here. Markdown browser commands are `:MarkdownPreview`, `:MarkdownPreviewToggle`, and `:MarkdownPreviewStop`.

## Maintenance and troubleshooting

### Useful commands

| Command | Purpose |
| --- | --- |
| `:Lazy` | Inspect plugin status and build errors |
| `:Lazy sync` | Install missing plugins, update plugins, and clean removed specifications |
| `:Lazy restore` | Restore plugin versions recorded in `lazy-lock.json` |
| `:Mason` | Inspect language servers and debug adapters |
| `:MasonLog` | Inspect Mason installation logs |
| `:checkhealth vim.lsp` | Check enabled configurations and attached clients |
| `:lua vim.print(vim.lsp.get_clients({ bufnr = 0 }))` | Inspect clients for the current buffer |
| `:checkhealth nvim-treesitter` | Check parsers and parser prerequisites |
| `:TSUpdate` | Update parsers after updating Tree-sitter |
| `:ConformInfo` | Check formatters and formatting logs |
| `:messages` | Inspect recent editor messages |
| `:verbose nmap <C-l>` | Find the active Normal-mode mapping and where it was set |
| `:verbose imap <C-l>` | Inspect overlapping Insert-mode handlers |
| `:KanagawaCompile` | Rebuild the compiled theme after changing its settings |

Lazy checks for updates and configuration changes without notifications. Stable plugin releases are preferred through `defaults.version = "*"`; required Tree-sitter and JDTLS API exceptions are documented in their specs. See the [version audit](docs/versions.md). The lockfile records plugin revisions; it does not pin Mason tool versions, project dependencies, or parser binaries. Review changes to it when updating plugins.

### Common symptoms

| Symptom | What to inspect |
| --- | --- |
| No language features | Check the current filetype, server installation in Mason, project root, and `:checkhealth vim.lsp` |
| TypeScript 7 tries to use `tsserver.js` | Restart Neovim, verify `<workspace>/node_modules/.bin/tsc --version`, and confirm the buffer has `tsc` rather than `ts_ls` attached |
| Wrong TypeScript server in a nested package | Check the lockfile-selected workspace root; the version probe looks for `node_modules/.bin/tsc` at that root |
| No Python LSP | Install `python-lsp-server`; the repository only supplies an optional override |
| Java does not start | Check the hard-coded JVM path, `config_linux`, launcher JAR, project root, and Mason installation |
| Java formatting does not match the bundled XML | The active profile is the external `TabsProfile`, not the bundled `GoogleStyle` |
| Java tests or debugging are missing | Verify Java debug/test packages and the JAR bundle values passed to JDTLS |
| Debugger cannot find `dapDebugServer.js` | Install `js-debug-adapter` through Mason and inspect the Node adapter path |
| A TypeScript launch profile fails | Check project-local `tsx`, the `.env` file, and whether the selected entry point exists |
| Live grep fails | Check that `rg` is executable and that the working directory is correct |
| A file is missing from search | Check Telescope's ignore patterns and the backend's ignore rules |
| Completion reports a missing native library | Inspect Blink's prebuilt download/build and the forced Rust matcher setting |
| Formatting does nothing | Use `:ConformInfo`; only Lua and HTML have explicit external formatters |
| Syntax highlighting or folds are missing | Check parser installation and Tree-sitter health, then restart after a parser startup failure |
| Clipboard mappings fail | Check Neovim's clipboard provider; the mappings explicitly use the `+` register |
| Icons render as boxes | Select a Nerd Font in the terminal |
| Theme changes do not appear | Run `:KanagawaCompile`, then reload or restart |

### Where to customize

| Change | File |
| --- | --- |
| Leader, indentation, search, undo, and window behavior | [`lua/config/options.lua`](lua/config/options.lua) |
| Global mappings | [`lua/config/keymaps.lua`](lua/config/keymaps.lua) |
| LSP mappings and attachment behavior | [`lua/config/lsp/attach.lua`](lua/config/lsp/attach.lua) |
| Diagnostic appearance and explicitly enabled servers | [`lua/config/lsp.lua`](lua/config/lsp.lua) |
| Automatically installed language servers | [`lua/plugins/languages/servers.lua`](lua/plugins/languages/servers.lua) |
| TypeScript selection policy | [`lua/config/lsp/typescript.lua`](lua/config/lsp/typescript.lua) |
| Java runtime, bundles, formatting, and refactoring | [`lua/config/lsp/java.lua`](lua/config/lsp/java.lua) |
| Completion mappings and sources | [`lua/plugins/completion/blink.lua`](lua/plugins/completion/blink.lua) |
| External formatters and save behavior | [`lua/plugins/editor/formatting.lua`](lua/plugins/editor/formatting.lua) |
| Debug launch profiles and keys | [`lua/config/dap/node.lua`](lua/config/dap/node.lua) and [`lua/plugins/debugging/dap.lua`](lua/plugins/debugging/dap.lua) |
| Parser installation and startup | [`lua/config/treesitter.lua`](lua/config/treesitter.lua) |
| Theme and transparency | [`lua/plugins/ui/theme.lua`](lua/plugins/ui/theme.lua) |

## Configuration details to know

### Mapping overlaps

The key tables describe the declared configuration. Plugin loading and buffer-local mappings can take precedence over a global mapping.

| Key | Competing declarations | Current implication |
| --- | --- | --- |
| Normal `Ctrl-l` | Global right-window navigation and Diffview's global file-panel toggle | Diffview can replace right-window navigation outside its own view; Oil's local refresh mapping takes priority in Oil |
| Normal `Space cl` | Run code lenses and toggle Trouble's LSP view | The Trouble key handler takes precedence; the Visual code-lens mapping remains |
| Insert `Ctrl-h` / `Ctrl-l` | Blink snippet/accept handlers and Autopair fast-warp | Behavior depends on the active plugin handlers; inspect Insert mappings when customizing either plugin |
| Normal `=` | Standard indentation operator and Gitsigns inline preview | This configuration assigns the key to hunk preview |

The previously reversed Gitsigns hunk descriptions and the generic description for `Space fo` have been corrected. The existing shortcut callbacks remain unchanged.

### Other implementation details

- Telescope's FZF native dependency is declared and built, but the configuration does not explicitly call `load_extension("fzf")`; do not infer that the native sorter is active merely because the dependency is installed.
- Java's test-JAR glob currently returns a string containing multiple matches rather than a flat Lua list of JAR paths. If test bundles fail to load, inspect `init_options.bundles` and flatten those paths when updating the Java configuration.
- Tree-sitter defers parser startup through scheduled callbacks, but starting a parser still happens on Neovim's main event loop. The configuration also marks failed languages for the session, which is why restarting can matter after parser installation.
- The bundled formatter XML and optional PyLSP override are available assets, not evidence that those integrations are active. Snippet expansion is supported, but no external snippet collection is installed.

This README describes the configuration in this checkout. It does not claim that every language server, Java bundle, or debug profile has been validated on every project or platform.

For choosing icon glyphs: [Nerd Font cheat sheet](https://www.nerdfonts.com/cheat-sheet).
