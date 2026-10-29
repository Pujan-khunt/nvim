# Understand the plugins before removing them

This guide records what each plugin contributes **in this configuration**, what to try next, and what would justify keeping or removing it. Every active plugin is retained for this pass.

Static configuration cannot tell us which features you actually use. “Overlap” means two tools have some related capabilities; it does not prove either is redundant. Start with a real task, try the relevant feature, and record whether it helped.

Read [architecture](architecture.md) for where settings live and [versions](versions.md) for the current release audit.

## Suggested review order

1. **Completion and editing:** Blink, LazyDev, Autopair, Autotag, Conform, Tree-sitter, Flash.
2. **Finding information:** Oil, Telescope, its native sorter, Trouble, and Snacks prompts.
3. **Git:** Gitsigns, Fugitive, Diffview, and Oil Git colors.
4. **Language/debug infrastructure:** native LSP, Mason, JDTLS, DAP, and their bridges.
5. **Presentation and secondary workflows:** statusline, notifications, progress, key hints, terminal, and Markdown.

For each category, answer: what problem did I install this for; what do I use today; what feature should I try; and what would I lose if I disabled it? Dependencies are evaluated together with their consumers.

## Plugin management

### lazy.nvim

[Upstream](https://github.com/folke/lazy.nvim) · [Configuration](../lua/config/lazy.lua)

- **Current role:** bootstrap, category imports, dependency ordering, loading triggers, builds, version selection, and lockfile restoration.
- **Try:** inspect `:Lazy profile` after an ordinary editing session. Distinguish startup loading from plugins loaded by opening files or using keys.
- **Decision:** retain while it provides these management features. Neovim's native package support is an alternative architecture to evaluate separately, not a reason to remove the manager during this cleanup.

## Completion and editing

### blink.cmp

[Upstream](https://github.com/saghen/blink.cmp) · [Configuration](../lua/plugins/completion/blink.lua)

- **Current role:** completion menus, ghost text, documentation, signature help, auto-brackets, and snippet navigation. The merged sources are now explicitly owned by this one file.
- **Try:** compare completion from LSP, paths, buffer text, and LazyDev. Test `Ctrl-l` accepting a result and navigating a snippet. Ghost text here is completion preview, not an AI agent.
- **Review:** snippets are enabled as a source, but no external snippet collection is installed. Decide whether you want snippets before adding one. Also review shared Autopair keys and whether forcing the Rust matcher is worth a hard failure when the library is unavailable.

### lazydev.nvim

[Upstream](https://github.com/folke/lazydev.nvim) · [Configuration](../lua/plugins/languages/lua.lua)

- **Current role:** improve Lua language-server knowledge of Neovim and plugin APIs, with a high-priority Blink source.
- **Try:** inspect completion and hover types for `vim.api`, `vim.lsp`, and a configured plugin. Compare this with adding every runtime directory to lua_ls manually.
- **Decision:** useful while maintaining Lua dotfiles. Its source is registered in Blink; there is no longer a second Blink specification hidden in the Lua category.

### ultimate-autopair.nvim

[Upstream](https://github.com/altermo/ultimate-autopair.nvim) · [Configuration](../lua/plugins/editor/pairs.lua)

- **Current role:** paired-character editing and fast-warp, with Insert/command-line `Ctrl-h` and `Ctrl-l` mappings.
- **Try:** edit nested calls and move an existing closing delimiter rather than retyping it. Check how those keys interact with completion and snippet placeholders.
- **Review:** the existing Oil-name `enabled` predicate runs during plugin resolution, not per buffer. A true Oil exclusion needs the plugin's buffer/filetype condition mechanism. Do not infer the plugin is redundant just because a language server can insert brackets after accepting completion.

### nvim-ts-autotag

[Upstream](https://github.com/windwp/nvim-ts-autotag) · [Configuration](../lua/plugins/editor/tags.lua)

- **Current role:** close markup tags and keep closing tags synchronized with renamed opening tags.
- **Try:** rename a nested HTML/JSX tag and compare the result with paired-character editing alone.
- **Decision:** distinct from Autopair's character-level behavior. Keep if synchronized tags save effort in the markup languages you actually edit.

### conform.nvim

[Upstream](https://github.com/stevearc/conform.nvim) · [Configuration](../lua/plugins/editor/formatting.lua)

- **Current role:** asynchronous formatting after save, `stylua` for Lua, `prettier` for HTML, and LSP fallback otherwise.
- **Try:** use `:ConformInfo` in Lua, HTML, TypeScript, and Go. Confirm the formatter that actually runs, rather than assuming Prettier formats every web file.
- **Review:** choose a formatting policy per language before expanding the table. An explicit formatter is valuable when its output should be consistent across editors and CI; LSP fallback is useful where the server is the intended formatter.

### nvim-treesitter

[Upstream](https://github.com/nvim-treesitter/nvim-treesitter) · [Spec](../lua/plugins/editor/treesitter.lua) · [Behavior](../lua/config/treesitter.lua)

- **Current role:** parser installation, syntax highlighting, indentation, and fold expressions using the rewritten `main` API.
- **Try:** compare syntax-aware folds and indentation in a language you know well. Parsers and language servers solve different problems.
- **Review:** the existing decoration-provider queue is more complex than a straightforward filetype setup. Its failure cache can suppress a language until restart, and scheduled folding changes use the current window. A later simplification should retry after installation and apply window settings to the intended window. Keep the plugin while evaluating that custom implementation separately.

### flash.nvim

[Upstream](https://github.com/folke/flash.nvim) · [Configuration](../lua/plugins/editor/flash.lua)

- **Current role:** `s` jumps, `S` syntax-node selection, and operator-pending remote/search actions.
- **Try:** use a remote operation to change text without first moving the cursor, then compare it with ordinary search and motions.
- **Configuration finding:** the old top-level `mode`, `incremental`, and `rainbow` options did not configure `search.mode`, `search.incremental`, or `label.rainbow`. Those ineffective overrides have been removed; the effective defaults remain. If you want fuzzy/incremental matching or rainbow labels, enable the correctly nested fields deliberately during this review.
- **Decision:** evaluate whether the label-based workflow is becoming muscle memory. Having it installed does not require replacing ordinary Vim motions.

## Files, search, and results

### oil.nvim

[Upstream](https://github.com/stevearc/oil.nvim) · [Configuration](../lua/plugins/navigation/files.lua)

- **Current role:** editable directory buffers with sizes/icons, trash deletion, and filesystem watching.
- **Try:** rename several files using normal buffer editing, then save once. Also use a split to inspect a file without abandoning the directory view.
- **Review:** simple operations currently skip confirmation. Understand that `:write` applies filesystem edits; this is a different task from finding an existing file in a picker.

### telescope.nvim

[Upstream](https://github.com/nvim-telescope/telescope.nvim) · [Configuration](../lua/plugins/navigation/search.lua)

- **Current role:** files, live grep, help, workspace symbols, references, and implementations.
- **Try:** resume a search with `Space fr`, send results to a list using Telescope's supported actions, and compare project grep with symbol-aware search.
- **Review:** Snacks can also provide pickers, but the current Snacks configuration primarily serves UI selection/input. Compare real workflows before choosing one search interface. The custom results title remains a personalization choice rather than a functional setting.

### telescope-fzf-native.nvim

[Upstream](https://github.com/nvim-telescope/telescope-fzf-native.nvim) · [Consumer](../lua/plugins/navigation/search.lua)

- **Current role:** declared/built native fuzzy-sorter dependency for Telescope.
- **Try:** explicitly load the FZF extension in a controlled comparison and test a large picker. The current config does not call `load_extension("fzf")`, so installation alone does not demonstrate that it is active.
- **Decision:** enable it deliberately if the sorter improves search, or remove the unused dependency after that comparison. It is not the external `fzf` program.

### trouble.nvim

[Upstream](https://github.com/folke/trouble.nvim) · [Configuration](../lua/plugins/navigation/diagnostics.lua)

- **Current role:** persistent diagnostics, symbols, LSP results, quickfix, and location-list views.
- **Try:** keep a buffer-diagnostics view open while fixing errors across several functions. Compare this with an ephemeral Telescope picker and native quickfix.
- **Review:** Normal `Space cl` overlaps the global code-lens action. Resolve that binding after choosing the preferred result-list workflow.

### snacks.nvim

[Upstream](https://github.com/folke/snacks.nvim) · [Configuration](../lua/plugins/ui/prompts.lua)

- **Current role:** replaces `vim.ui.select` and `vim.ui.input` for selection menus and text prompts, including code actions and renames.
- **Try:** compare a rename/code-action prompt with a file picker. Those are different interfaces even though both may look like floating lists.
- **Review:** most Snacks modules are not enabled. Explore a module only when it addresses a concrete need; installing Snacks does not mean every other UI plugin should be replaced by it.

## Git workflows

### gitsigns.nvim

[Upstream](https://github.com/lewis6991/gitsigns.nvim) · [Configuration](../lua/plugins/git/signs.lua)

- **Current role:** change signs, `]h` / `[h` navigation, and inline hunk previews.
- **Try:** stage/reset a single hunk and inspect line blame through Gitsigns commands.
- **Decision:** valuable for file-local Git work. Its Normal `=` mapping replaces the indentation operator; decide whether that tradeoff still suits your editing habits.

### vim-fugitive

[Upstream](https://github.com/tpope/vim-fugitive) · [Configuration](../lua/plugins/git/fugitive.lua)

- **Current role:** repository status and Git command interface through `Space g` / `:Git`.
- **Try:** stage selected changes, inspect a commit, and complete a commit without leaving Neovim.
- **Decision:** distinguish repository operations from Gitsigns' local hunks and Diffview's review views. If all commits still happen in a terminal, investigate the workflow before deciding whether the plugin earns its place.

### diffview.nvim

[Upstream](https://github.com/sindrets/diffview.nvim) · [Configuration](../lua/plugins/git/diffview.lua)

- **Current role:** multi-file change reviews and repository/current-file history, with dedicated diff tabs.
- **Try:** review a commit range and inspect the evolution of one file. Its merge-conflict workflow may be more useful than a plain two-file diff when resolving a real conflict.
- **Review:** the panel toggle is currently bound globally to `Ctrl-l`, replacing right-window navigation. A later fix should scope that mapping to Diffview rather than losing a familiar navigation key everywhere.

### oil-git.nvim

[Upstream](https://github.com/benomahony/oil-git.nvim) · [Configuration](../lua/plugins/git/oil.lua)

- **Current role:** Git-state colors for filenames in Oil.
- **Try:** navigate a directory containing modified, untracked, and renamed files, and see whether the colors help locate work.
- **Decision:** this is optional visual context. Gitsigns does not replace directory-level status, but keeping this plugin is only worthwhile if the extra colors are useful to you.

## Language-server infrastructure

### mason.nvim

[Upstream](https://github.com/mason-org/mason.nvim) · [Configuration](../lua/plugins/languages/servers.lua)

- **Current role:** installs external language servers and debug tools into editor-managed directories.
- **Try:** inspect an installed package, its executable links, and its log in `:Mason` / `:MasonLog`.
- **Review:** Mason is not the LSP client and does not install every required language runtime. Its tool versions are independent of the Lazy lockfile.

### mason-lspconfig.nvim

[Upstream](https://github.com/mason-org/mason-lspconfig.nvim) · [Configuration](../lua/plugins/languages/servers.lua)

- **Current role:** maps server names to Mason packages, requests installations, and enables eligible installed configurations.
- **Try:** compare `ensure_installed` with the set of actually installed/enabled servers. The current list is not an allowlist: other installed servers can auto-enable.
- **Review:** explicitly managed Lua, Java, and TypeScript startup is excluded from automatic enablement. Decide later whether all other installed servers should continue to auto-start.

### nvim-lspconfig

[Upstream](https://github.com/neovim/nvim-lspconfig) · [Entry point](../lua/config/lsp.lua)

- **Current role:** reusable default server commands, filetypes, root discovery, and settings. Neovim itself implements the LSP client.
- **Try:** read the resolved `vim.lsp.config.tsc` or `vim.lsp.config.lua_ls` and compare it with the small local overrides.
- **Decision:** native `vim.lsp.config` does not make this collection of server defaults redundant. The current setup already uses the modern enable/configure APIs rather than the old `require("lspconfig").SERVER.setup()` pattern.

### nvim-jdtls

[Upstream](https://github.com/mfussenegger/nvim-jdtls) · [Spec](../lua/plugins/languages/java.lua) · [Behavior](../lua/config/lsp/java.lua)

- **Current role:** Java refactoring, inherited symbols, test actions, and Java debugger integration on top of JDTLS.
- **Try:** extract a method, inspect inherited members, and debug a test with correctly loaded bundles.
- **Review:** runtime paths, the external formatter profile, workspace-name collisions, and the multi-JAR glob remain explicit follow-up work. Confirm those foundations before judging the plugin by a failed Java test run. A plain LSP client alone does not provide all of these Java extensions.

## Debugging

### nvim-dap

[Upstream](https://github.com/mfussenegger/nvim-dap) · [Spec](../lua/plugins/debugging/dap.lua) · [Node profiles](../lua/config/dap/node.lua)

- **Current role:** Debug Adapter Protocol client, breakpoints, stepping, and four Node/JS/TS profiles.
- **Try:** use a conditional breakpoint and inspect values while attaching to an already-running Node inspector. Compare attach with the project-specific `tsx` launch profiles.
- **Review:** DAP is not a debugger implementation or a test runner. The external adapter and runtime must work first. Keep project-specific defaults visibly labeled rather than assuming every repository has Iny's entry point and `.env`.

### nvim-dap-ui

[Upstream](https://github.com/rcarriga/nvim-dap-ui) · [Configuration](../lua/plugins/debugging/dap.lua)

- **Current role:** debugger panels that open/close with session lifecycle events.
- **Try:** inspect scopes, watches, call stacks, and the REPL during a real debugging session.
- **Decision:** the core DAP client can be used without this UI, but panels are worthwhile if they make inspection easier. Closing the UI is not the same as terminating the debug session.

### mason-nvim-dap.nvim

[Upstream](https://github.com/jay-babu/mason-nvim-dap.nvim) · [Configuration](../lua/plugins/debugging/dap.lua)

- **Current role:** install debug-adapter packages through Mason. The identifiers are now `delve`, `javadbg`, `javatest`, and `js`.
- **Try:** trace one identifier to its actual package name, then to the executable configured in DAP.
- **Review:** identifiers and package names are different namespaces. The prior `js-debug-adapter` / `go-debug-adapter` list mixed them, so automatic installation could silently omit an intended tool. Explicit Node and JDTLS integration is still required after installation.

### nvim-dap-go

[Upstream](https://github.com/leoluz/nvim-dap-go) · [Configuration](../lua/plugins/debugging/go.lua)

- **Current role:** Delve integration and nearest/last Go test debugging.
- **Try:** debug a failing test with `Space dgt`, then rerun it with `Space dgl` after moving elsewhere in the code.
- **Decision:** useful if Go debugging is part of your workflow. The plugin depends on a working Go toolchain and Delve; it does not replace them.

## Presentation, terminal, and Markdown

### kanagawa.nvim

[Upstream](https://github.com/rebelot/kanagawa.nvim) · [Configuration](../lua/plugins/ui/theme.lua)

- **Current role:** transparent theme, custom floating-window highlights, and compiled color settings.
- **Try:** check readability of diagnostic, Git, completion, and floating-window highlights in your actual terminal background.
- **Review:** recompilation matters when settings change. Transparency and compilation are conscious maintenance choices, not requirements for a usable theme.

### lualine.nvim

[Upstream](https://github.com/nvim-lualine/lualine.nvim) · [Configuration](../lua/plugins/ui/statusline.lua)

- **Current role:** one global statusline with Git, diagnostics, file information, available external formatter names, and position.
- **Try:** notice which components you actually read during editing, then simplify components that add noise.
- **Review:** the formatter component lists Conform's external candidates, so an empty label does not prove an LSP formatter is unavailable. A native statusline is an alternative only if the plugin stops providing useful presentation.

### nvim-notify

[Upstream](https://github.com/rcarriga/nvim-notify) · [Configuration](../lua/plugins/ui/notifications.lua)

- **Current role:** compact replacements for ordinary `vim.notify` messages.
- **Try:** inspect notification history after a tool error rather than relying on a two-second popup.
- **Review:** compare this with native messages or a chosen Snacks notifier. Do not conflate ordinary notifications with LSP work progress.

### fidget.nvim

[Upstream](https://github.com/j-hui/fidget.nvim) · [Configuration](../lua/plugins/ui/lsp_progress.lua)

- **Current role:** LSP work-done progress feedback using default settings.
- **Try:** open a project that needs indexing and see whether the progress indication explains the wait.
- **Decision:** keep if that feedback is useful. It is not redundant with Notify merely because both draw small UI elements.

### which-key.nvim

[Upstream](https://github.com/folke/which-key.nvim) · [Configuration](../lua/plugins/ui/key_hints.lua)

- **Current role:** explain partial shortcuts and display buffer-local keys through `Space ?`.
- **Try:** pause after a leader prefix while learning a less-used workflow. Add a description to a useful mapping that is otherwise hidden.
- **Review:** the filter intentionally hides mappings without descriptions. Key groups could improve discovery after conflicts and namespaces are settled.

### toggleterm.nvim

[Upstream](https://github.com/akinsho/toggleterm.nvim) · [Configuration](../lua/plugins/terminal.lua)

- **Current role:** a reusable floating shell toggled with `Ctrl-\`, following directory changes.
- **Try:** run a long-lived development command, hide the terminal, and return to the same process.
- **Decision:** compare persistent floating-terminal management with native `:terminal`. Retain the plugin if it removes repetitive window/process management; do not assume Terminal-mode scroll mappings behave like Normal-mode editor keys.

### render-markdown.nvim

[Upstream](https://github.com/MeanderingProgrammer/render-markdown.nvim) · [Configuration](../lua/plugins/markdown.lua)

- **Current role:** improve Markdown's appearance inside the editing buffer.
- **Try:** edit a document with headings, tables, lists, and fenced code while remaining in Neovim.
- **Decision:** this serves editing/reading in the buffer. It is not a browser rendering of the published document.

### markdown-preview.nvim

[Upstream](https://github.com/iamcco/markdown-preview.nvim) · [Configuration](../lua/plugins/markdown.lua)

- **Current role:** an external browser preview, with its application dependencies built through npm.
- **Try:** preview the same document used above and decide whether browser output answers a question the buffer renderer does not.
- **Review:** compare output and maintenance cost, including the Node build. Keeping both Markdown plugins is justified only if both workflows are useful to you.

## Supporting dependencies

### plenary.nvim

[Upstream](https://github.com/nvim-lua/plenary.nvim) · Declared by Telescope.

- **Current role:** shared Lua utilities used by consumers such as Telescope and Diffview.
- **Review:** it has no personal editing workflow or user keybinding. Evaluate it through its consumers; a dependency is not unused simply because you never call it directly.

### nvim-nio

[Upstream](https://github.com/nvim-neotest/nvim-nio) · Declared with DAP UI.

- **Current role:** async primitives used by DAP UI.
- **Review:** keep it while its consumer requires it. “No keymaps” is not a removal criterion for an infrastructure library.

### nvim-web-devicons

[Upstream](https://github.com/nvim-tree/nvim-web-devicons) · Declared with Lualine and Markdown rendering.

- **Current role:** filetype/icon data used by UI consumers.
- **Try:** compare icon readability with the terminal font you actually use.
- **Review:** remove only after checking every icon consumer or deliberately choosing a text-only UI. The Nerd Font itself is a terminal setting, not something this plugin installs.

## Decisions still belong to you

The concrete candidates for a later discussion are the inactive FZF integration, Autopair/Blink key sharing, the two search/picker ecosystems, the two Markdown reading workflows, notification presentation, and the custom parser startup implementation. None has been removed or replaced here.

Use one category for several real tasks before choosing. We can then improve a plugin's configuration, keep it unchanged, or remove it with a clear account of the workflow being replaced.
