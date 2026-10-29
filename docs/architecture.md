# Reading and maintaining this configuration

This is still a personal, hand-written configuration. The reorganization keeps all active plugins and familiar workflows, gives each setting an obvious owner, and separates installation declarations from behavior that needs more explanation.

## Read it in this order

1. [`init.lua`](../init.lua) shows the complete startup sequence.
2. [`config/options.lua`](../lua/config/options.lua) defines editing defaults and the leader key.
3. [`config/keymaps.lua`](../lua/config/keymaps.lua) contains global editor mappings.
4. [`config/autocmds.lua`](../lua/config/autocmds.lua) contains editor events unrelated to language servers.
5. [`config/lazy.lua`](../lua/config/lazy.lua) bootstraps Lazy and explicitly imports each plugin category.
6. [`config/lsp.lua`](../lua/config/lsp.lua) defines diagnostic presentation and starts explicitly managed clients.
7. Open the plugin file for the workflow you want to understand, then follow any helper it calls.

For the reason each plugin exists and what to try before removing it, read the [plugin review](plugin-review.md). For the live upstream check and version policy, read [versions](versions.md).

## Directory responsibilities

```text
init.lua
lua/
  config/
    options.lua             Editor defaults
    keymaps.lua             Global editor shortcuts
    autocmds.lua            General editor events
    lazy.lua                Plugin manager bootstrap, categories, version policy
    lsp.lua                 Diagnostics and explicit language-client startup
    lsp/
      attach.lua            LSP buffer-local shortcuts and attachment rules
      typescript.lua        Project-local native/legacy server selection
      java.lua              Per-project JDTLS setup, settings, bundles, Java keys
    dap/
      node.lua              Node adapter and JS/TS launch/attach profiles
    treesitter.lua          Existing parser installation/startup implementation
    eclipse-formatter.xml   Available GoogleStyle profile; currently not selected
  plugins/
    completion/             Blink presentation, sources, and completion keys
    debugging/              DAP client/UI, adapter installer, Go integration
    editor/                 Formatting, syntax, pairs, tags, Flash
    git/                    Fugitive, Gitsigns, Diffview, Oil Git colors
    languages/              Mason/LSP infrastructure, LazyDev, Java plugin
    navigation/             Oil, Telescope, Trouble
    ui/                     Theme, statusline, prompts, notifications, progress, hints
    terminal.lua            Floating terminal
    markdown.lua            In-buffer rendering and browser preview
after/
  lsp/                      Overrides merged into upstream LSP defaults
  ftplugin/java.lua         Small entry point that runs Java setup for each buffer
```

`plugins/` says **what is installed, when it loads, and its ordinary options**. `config/` contains **editor behavior and implementations worth naming separately**. `after/` uses Neovim's own configuration discovery; it is not another custom loader.

## How plugin specifications work

Lazy reads every explicitly imported category and merges dependencies before loading plugins. Reading a specification should not start a language server, register arbitrary editor behavior, or do network work.

| Field | Responsibility here |
| --- | --- |
| `dependencies` | Other plugins that must be available/configured first; not external programs |
| `opts` | Ordinary setup options; Lazy calls the plugin's setup function |
| `config` | Explicit setup when options alone cannot describe the integration |
| `init` | Behavior that must exist before loading, such as a `vim.g` setting or UI override |
| `keys`, `cmd`, `ft`, `event` | Loading triggers and entry points |
| `build` | Install/update-time work, not something to run on every buffer |
| `priority` | Startup ordering for eager plugins, such as the colorscheme |

These fields are documented in [Lazy's plugin specification](https://lazy.folke.io/spec). Prefer `opts` over an unnecessary `config = function() require(...).setup({}) end` wrapper. Use a named helper when the configuration has project discovery, lifecycle rules, or substantial executable logic.

Do not define the same plugin's options in a second category to change unrelated settings. That made Blink's source ordering depend on an implicit merge. Completion now has one owner; the Lua file declares only LazyDev itself.

## Lua and Neovim conventions

- Use `local` for implementation details. Reserve `vim.g` for actual editor/plugin globals.
- Use `vim.keymap.set` with a meaningful description. Add `buffer = bufnr` for language-specific mappings.
- Use named, cleared autocommand groups so reloading setup does not accumulate handlers.
- Use modern APIs available in the supported Neovim version: `vim.uv`, `vim.hl`, `vim.fs`, `vim.system`, and `vim.lsp.config` / `vim.lsp.enable`.
- Call client methods with `client:notify(...)`, `client:request(...)`, and similar method syntax.
- Keep dynamic project setup inside a function. `require()` caches a module, so computing Java roots at module scope would accidentally reuse the first project's values.
- Prefer `stdpath()` and `vim.fs.joinpath()` for portable editor-owned paths. Existing Java hard-coded paths remain an explicit follow-up item.
- Do not add a generic configuration framework or a wrapper for every Neovim API. A direct call is easier to look up in `:help`.
- Use the repository's two-space StyLua settings. Run `stylua --check .` before reviewing Lua changes.

Comments should explain **why a choice exists, when it runs, or what assumption it makes**. Avoid narrating an obvious assignment, retaining dead implementations in comments, or calling scheduled work a background thread.

## Scope and lifetime matter

| Lifetime | Examples | What to watch |
| --- | --- | --- |
| Editor session | Global options, plugin specifications, global keys | An `enabled` predicate is not a per-buffer switch |
| Buffer | LSP mappings, Java indentation, inlay hints | Use the actual buffer number rather than assuming the current buffer |
| Window | Folds, split layout | A scheduled callback can run after the current window has changed |
| Project | TypeScript server choice, Java workspace | Resolve the project before caching values |
| Install/update | Native builds, parser updates, Markdown app dependencies | Keep this work out of ordinary key handlers |

The first pass deliberately retains the existing parser queue and Java project assumptions. Moving them into named modules makes the remaining issues easier to review; it does not make those policies automatically correct.

## Keybinding ownership

Global editing shortcuts belong in `config/keymaps.lua`. Plugin keys belong with their plugin. Shared LSP actions belong in `config/lsp/attach.lua`; Java-specific actions belong in the Java helper.

Mappings that currently overlap are retained for the review:

- Normal `Ctrl-l`: right-window navigation versus Diffview's global panel toggle.
- Normal `Space cl`: run code lenses versus Trouble's LSP list.
- Insert `Ctrl-h` / `Ctrl-l`: Blink snippet/accept behavior versus Autopair fast-warp.

Use `:verbose nmap <C-l>` or `:verbose imap <C-l>` to see the winner in the current context. A buffer-local map can override either global declaration. Preserve a familiar binding until its replacement workflow has been chosen.

## Version and tool ownership

`defaults.version = "*"` follows stable plugin releases where supported. Explicit maintained-branch exceptions are documented in their specs. `lazy-lock.json` records the exact selected commits; it is what makes a known setup reproducible.

These are separate update systems:

| Component | Owner |
| --- | --- |
| Neovim executable | System installation; outside the dotfiles |
| Plugin Lua/Vim code | Lazy and `lazy-lock.json` |
| Language servers/debug adapter programs | Mason or the system installation |
| Project TypeScript, `tsx`, project dependencies | The project's package manager |
| Tree-sitter parser binaries | The installed Tree-sitter revision and its parser definitions |
| `stylua`, `prettier`, clipboard tools | Available executable/package installation |

Updating Lazy plugins does not update all of the other rows. See the dated version report rather than assuming a new lockfile means every tool is current.

## What changed in this pass

- Grouped specifications by workflow, with purpose/loading comments at their entry points.
- Kept all 35 active plugins/dependencies, plus Lazy itself.
- Moved LSP attachment, Java, Node DAP, and parser behavior into named helpers.
- Consolidated Blink's previously merged effective source list without changing it.
- Removed inactive commented implementations and a duplicate Bash parser request.
- Removed Flash overrides that did not address its nested search/label options; kept its effective defaults for review.
- Corrected misleading key descriptions and added a description to the quickfix toggle.
- Delayed Telescope module loading until an implementation/reference action is used.
- Updated the optional Python client notification to method syntax and guarded a missing root.
- Corrected Mason DAP adapter identifiers and declared its Mason dependency explicitly.
- Added stable-release policy and a new audited lockfile; Tree-sitter and JDTLS retain the maintained branches required by their existing APIs.

No plugin was eliminated, no search backend was replaced, and no conflicting shortcut was reassigned. The old `friendly-snippets` lock entry was stale: its specification was already commented out before this pass, so pruning that entry does not remove an active plugin.

## Review and validation

Use the configuration as the source of truth, not just this documentation:

```vim
:Lazy
:Lazy profile
:checkhealth vim.lsp
:ConformInfo
:checkhealth nvim-treesitter
```

When refactoring, compare the resolved plugin list, merged options, and key definitions before and after. Then test startup and the workflows affected by the change. For TypeScript, open older and newer projects in the same session and verify exactly one TypeScript client per buffer.

Java debugging and browser previews require their real external environment; a successful Lua syntax check is not a substitute for exercising those workflows.
