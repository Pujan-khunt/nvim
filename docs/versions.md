# Version policy and audit

Upstream plugin references checked on **2026-10-20**; validation completed on **2026-10-21**. This is a dated report, not a claim that these versions remain latest indefinitely.

## Policy

Use the latest stable plugin release where one exists, and the maintained branch where no stable tag exists. Lazy expresses this as `defaults.version = "*"`. The lockfile records exact commits. Review breaking changes when a new stable major version appears.

Tree-sitter is an explicit API exception: its old `v0.10.0` release belongs to the previous implementation, while this configuration uses the rewritten `main` API. It therefore keeps `branch = "main"` and `version = false`. JDTLS is another compatibility exception: stable `0.2.0` lacks `extended_symbols()`, already used by the Java mappings, so it follows `master` until a supporting stable release exists. Ultimate Autopair follows its maintained `v0.6` branch because it has no matching stable release tags.

References: [Lazy versioning](https://lazy.folke.io/spec/versioning), [Tree-sitter API/requirements](https://github.com/nvim-treesitter/nvim-treesitter#quickstart).

## Plugin revisions

### 2026-10-29 C++ debugging follow-up

Single-file C++ debugging adds Mason's **CodeLLDB 1.12.3** and uses the installed
**g++ 15.2.0**. Live testing on Neovim **0.12.4** exposed a terminal-reuse failure in
`nvim-dap` **0.10.0** (`Terminal already connected to buffer`). The maintained branch
uses native terminal jobs and passes consecutive launches, terminal stdin, testcase-file
stdin, breakpoint/local-variable inspection, stepping, normal exit, and compilation-failure
checks. `nvim-dap` therefore uses `branch = "master"`, `version = false`, locked to
[`cfa2d58f`](https://github.com/mfussenegger/nvim-dap/commit/cfa2d58f4537aca6ca83e2de1a0d9f1491121264).
Other plugin revisions were not updated for this change. The table below retains the original
October 20 audit; the current `lazy-lock.json` takes precedence.

### Original audit

The upstream references below were read from each project's Git remote with `git ls-remote --symref`, including annotated-tag targets. They are not inferred from the installed plugin directory. The selected revisions were applied with `:Lazy restore` and the installed HEADs were compared with the lockfile.

**36 managed entries**, including Lazy; **26 selected commits changed** from the baseline. All 35 active plugins/dependencies are retained. The disabled `friendly-snippets` entry was stale lock metadata and is no longer recorded.

| Plugin | Selected release / branch | Locked commit | Selection |
| --- | --- | --- | --- |
| [blink.cmp](https://github.com/saghen/blink.cmp) | [v1.10.2](https://github.com/saghen/blink.cmp/tree/v1.10.2) | [`78336bc8`](https://github.com/saghen/blink.cmp/commit/78336bc89ee5365633bcf754d93df01678b5c08f) | Latest stable tag |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | [v9.1.0](https://github.com/stevearc/conform.nvim/tree/v9.1.0) | [`3543d000`](https://github.com/stevearc/conform.nvim/commit/3543d000dafbc41cc7761d860cfdb24e82154f75) | Latest stable tag |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | [main](https://github.com/sindrets/diffview.nvim/tree/main) | [`4516612f`](https://github.com/sindrets/diffview.nvim/commit/4516612fe98ff56ae0415a259ff6361a89419b0a) | Maintained branch; no stable tag |
| [fidget.nvim](https://github.com/j-hui/fidget.nvim) | [v2.0.0](https://github.com/j-hui/fidget.nvim/tree/v2.0.0) | [`e1a07a5e`](https://github.com/j-hui/fidget.nvim/commit/e1a07a5e46fb65a45a0c76870140bd2d16a73ebf) | Latest stable tag |
| [flash.nvim](https://github.com/folke/flash.nvim) | [v2.1.0](https://github.com/folke/flash.nvim/tree/v2.1.0) | [`ec0bf284`](https://github.com/folke/flash.nvim/commit/ec0bf2842189f65f60fd40bf3557cac1029cc932) | Latest stable tag |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | [v2.1.0](https://github.com/lewis6991/gitsigns.nvim/tree/v2.1.0) | [`a462f416`](https://github.com/lewis6991/gitsigns.nvim/commit/a462f416e2ce4744531c6256252dee99a7d34a83) | Latest stable tag |
| [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | [master](https://github.com/rebelot/kanagawa.nvim/tree/master) | [`bb85e4bf`](https://github.com/rebelot/kanagawa.nvim/commit/bb85e4bfc8d89b0e62c8fa53ccdd13d12e2f77b3) | Maintained branch; no stable tag |
| [lazy.nvim](https://github.com/folke/lazy.nvim) | [v11.17.5](https://github.com/folke/lazy.nvim/tree/v11.17.5) | [`85c7ff37`](https://github.com/folke/lazy.nvim/commit/85c7ff3711b730b4030d03144f6db6375044ae82) | Latest stable tag |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | [v1.10.0](https://github.com/folke/lazydev.nvim/tree/v1.10.0) | [`01bc2aac`](https://github.com/folke/lazydev.nvim/commit/01bc2aacd51cf9021eb19d048e70ce3dd09f7f93) | Latest stable tag |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | [master](https://github.com/nvim-lualine/lualine.nvim/tree/master) | [`221ce6b2`](https://github.com/nvim-lualine/lualine.nvim/commit/221ce6b2d999187044529f49da6554a92f740a96) | Maintained branch; no stable tag |
| [markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim) | [v0.0.10](https://github.com/iamcco/markdown-preview.nvim/tree/v0.0.10) | [`9becceee`](https://github.com/iamcco/markdown-preview.nvim/commit/9becceee5740b7db6914da87358a183ad11b2049) | Latest stable tag |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | [v2.3.0](https://github.com/mason-org/mason-lspconfig.nvim/tree/v2.3.0) | [`a5671269`](https://github.com/mason-org/mason-lspconfig.nvim/commit/a5671269a1ddfa7790cdf97c14e600e269da550f) | Latest stable tag |
| [mason-nvim-dap.nvim](https://github.com/jay-babu/mason-nvim-dap.nvim) | [v2.5.2](https://github.com/jay-babu/mason-nvim-dap.nvim/tree/v2.5.2) | [`e51f9b25`](https://github.com/jay-babu/mason-nvim-dap.nvim/commit/e51f9b259f066c4347f9a79ffde54c29a0619384) | Latest stable tag |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | [v2.3.1](https://github.com/mason-org/mason.nvim/tree/v2.3.1) | [`2a6940af`](https://github.com/mason-org/mason.nvim/commit/2a6940af80375532e5e9e7c1f2fc6319a1b7a69d) | Latest stable tag |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | [0.10.0](https://github.com/mfussenegger/nvim-dap/tree/0.10.0) | [`6a5bba0d`](https://github.com/mfussenegger/nvim-dap/commit/6a5bba0ddea5d419a783e170c20988046376090d) | Latest stable tag |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | [main](https://github.com/leoluz/nvim-dap-go/tree/main) | [`b4421153`](https://github.com/leoluz/nvim-dap-go/commit/b4421153ead5d726603b02743ea40cf26a51ed5f) | Maintained branch; no stable tag |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | [v4.0.0](https://github.com/rcarriga/nvim-dap-ui/tree/v4.0.0) | [`f7d75cca`](https://github.com/rcarriga/nvim-dap-ui/commit/f7d75cca202b52a60c520ec7b1ec3414d6e77b0f) | Latest stable tag |
| [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls) | [master](https://github.com/mfussenegger/nvim-jdtls/tree/master) | [`6e9d953f`](https://github.com/mfussenegger/nvim-jdtls/commit/6e9d953f0b82bccdb834cfde0e893f3119c22592) | API compatibility exception |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | [v2.12.0](https://github.com/neovim/nvim-lspconfig/tree/v2.12.0) | [`4d363f93`](https://github.com/neovim/nvim-lspconfig/commit/4d363f93c3581b9212a24f7a830d7590b3f050af) | Latest stable tag |
| [nvim-nio](https://github.com/nvim-neotest/nvim-nio) | [v1.10.1](https://github.com/nvim-neotest/nvim-nio/tree/v1.10.1) | [`21f5324b`](https://github.com/nvim-neotest/nvim-nio/commit/21f5324bfac14e22ba26553caf69ec76ae8a7662) | Latest stable tag |
| [nvim-notify](https://github.com/rcarriga/nvim-notify) | [v3.15.0](https://github.com/rcarriga/nvim-notify/tree/v3.15.0) | [`a3020c2c`](https://github.com/rcarriga/nvim-notify/commit/a3020c2cf4dfc4c4f390c4a21e84e35e46cf5d17) | Latest stable tag |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | [main](https://github.com/nvim-treesitter/nvim-treesitter/tree/main) | [`29212d82`](https://github.com/nvim-treesitter/nvim-treesitter/commit/29212d826054bb2948fa9d3a99eca9bf6a050eb2) | API exception |
| [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | [main](https://github.com/windwp/nvim-ts-autotag/tree/main) | [`d7220b55`](https://github.com/windwp/nvim-ts-autotag/commit/d7220b55e16ed3c04e88086256def5d282429493) | Maintained branch; no stable tag |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | [v0.100](https://github.com/nvim-tree/nvim-web-devicons/tree/v0.100) | [`5b906789`](https://github.com/nvim-tree/nvim-web-devicons/commit/5b9067899ee6a2538891573500e8fd6ff008440f) | Latest stable tag |
| [oil-git.nvim](https://github.com/benomahony/oil-git.nvim) | [main](https://github.com/benomahony/oil-git.nvim/tree/main) | [`95b0d83f`](https://github.com/benomahony/oil-git.nvim/commit/95b0d83f70e5e3e889f4d2f8b70eba5185ff67b6) | Maintained branch; no stable tag |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | [v2.16.0](https://github.com/stevearc/oil.nvim/tree/v2.16.0) | [`17c0a8fa`](https://github.com/stevearc/oil.nvim/commit/17c0a8faaf48298a0c0cfb0d757c0eaee4ff7a32) | Latest stable tag |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | [v0.1.4](https://github.com/nvim-lua/plenary.nvim/tree/v0.1.4) | [`50012918`](https://github.com/nvim-lua/plenary.nvim/commit/50012918b2fc8357b87cff2a7f7f0446e47da174) | Latest stable tag |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | [v8.14.0](https://github.com/MeanderingProgrammer/render-markdown.nvim/tree/v8.14.0) | [`640a3ec6`](https://github.com/MeanderingProgrammer/render-markdown.nvim/commit/640a3ec6d538bad17c328be373c7cad0293d9589) | Latest stable tag |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | [v2.31.0](https://github.com/folke/snacks.nvim/tree/v2.31.0) | [`e6fd58c8`](https://github.com/folke/snacks.nvim/commit/e6fd58c82f2f3fcddd3fe81703d47d6d48fc7b9f) | Latest stable tag |
| [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | [main](https://github.com/nvim-telescope/telescope-fzf-native.nvim/tree/main) | [`b25b749b`](https://github.com/nvim-telescope/telescope-fzf-native.nvim/commit/b25b749b9db64d375d782094e2b9dce53ad53a40) | Maintained branch; no stable tag |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | [v0.2.2](https://github.com/nvim-telescope/telescope.nvim/tree/v0.2.2) | [`5255aa27`](https://github.com/nvim-telescope/telescope.nvim/commit/5255aa27c422de944791318024167ad5d40aad20) | Latest stable tag |
| [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | [v2.13.1](https://github.com/akinsho/toggleterm.nvim/tree/v2.13.1) | [`50ea089f`](https://github.com/akinsho/toggleterm.nvim/commit/50ea089fc548917cc3cc16b46a8211833b9e3c7c) | Latest stable tag |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | [v3.7.1](https://github.com/folke/trouble.nvim/tree/v3.7.1) | [`748ca278`](https://github.com/folke/trouble.nvim/commit/748ca2789044607f19786b1d837044544c55e80a) | Latest stable tag |
| [ultimate-autopair.nvim](https://github.com/altermo/ultimate-autopair.nvim) | [v0.6](https://github.com/altermo/ultimate-autopair.nvim/tree/v0.6) | [`6b58234d`](https://github.com/altermo/ultimate-autopair.nvim/commit/6b58234de921437836efe27714b2026ed2ee235a) | Maintained branch; no stable tag |
| [vim-fugitive](https://github.com/tpope/vim-fugitive) | [v3.7](https://github.com/tpope/vim-fugitive/tree/v3.7) | [`96c1009f`](https://github.com/tpope/vim-fugitive/commit/96c1009fcf8ce60161cc938d149dd5a66d570756) | Latest stable tag |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | [v3.17.0](https://github.com/folke/which-key.nvim/tree/v3.17.0) | [`fcbf4eea`](https://github.com/folke/which-key.nvim/commit/fcbf4eea17cb299c02557d576f0d568878e354a4) | Latest stable tag |

Selecting stable tags can move an installation back from a newer development commit. That is an intentional release-policy change, not an assertion that the former branch-head setup was universally outdated. Plugins without releases remain locked to the audited branch commit until the next update.

## Neovim and external tools

The installed editor is **Neovim 0.12.4**. The [upstream latest stable release](https://github.com/neovim/neovim/releases/tag/v0.12.6) is **0.12.6** at the time of this check. The system Neovim installation was not replaced during the dotfiles refactor.

Mason programs are independent of plugin revisions. The following compares installed receipts with the **locally cached Mason registry**; it is not a separate live upstream release check for every tool.

| Mason package | Installed receipt | Cached registry target |
| --- | --- | --- |
| `astro-language-server` | `pkg:npm/%40astrojs/language-server@2.17.2` | `pkg:npm/%40astrojs/language-server@2.17.2` |
| `buf` | `pkg:github/bufbuild/buf@v1.74.0` | `pkg:github/bufbuild/buf@v1.74.0` |
| `clangd` | `pkg:github/clangd/clangd@23.1.0` | `pkg:github/clangd/clangd@23.1.0` |
| `delve` | `pkg:golang/github.com/go-delve/delve@v1.27.2#cmd/dlv` | `pkg:golang/github.com/go-delve/delve@v1.27.2#cmd/dlv` |
| `dockerfile-language-server` | `pkg:npm/dockerfile-language-server-nodejs@0.15.0` | `pkg:npm/dockerfile-language-server-nodejs@0.15.0` |
| `gopls` | `pkg:golang/golang.org/x/tools/gopls@v0.23.0` | `pkg:golang/golang.org/x/tools/gopls@v0.23.0` |
| `java-debug-adapter` | `pkg:openvsx/vscjava/vscode-java-debug@0.59.0` | `pkg:openvsx/vscjava/vscode-java-debug@0.59.0` |
| `java-test` | `pkg:openvsx/vscjava/vscode-java-test@0.46.0` | `pkg:openvsx/vscjava/vscode-java-test@0.46.0` |
| `jdtls` | `pkg:generic/eclipse/eclipse.jdt.ls@v1.61.0` | `pkg:generic/eclipse/eclipse.jdt.ls@v1.62.0` |
| `js-debug-adapter` | `pkg:github/microsoft/vscode-js-debug@v1.140.0` | `pkg:github/microsoft/vscode-js-debug@v1.140.0` |
| `json-lsp` | `pkg:npm/vscode-langservers-extracted@4.10.0` | `pkg:npm/vscode-langservers-extracted@4.10.0` |
| `lua-language-server` | `pkg:github/luals/lua-language-server@3.19.2` | `pkg:github/LuaLS/lua-language-server@3.19.2` |
| `rust-analyzer` | `pkg:github/rust-lang/rust-analyzer@2026-10-12` | `pkg:github/rust-lang/rust-analyzer@2026-10-12` |
| `tailwindcss-language-server` | `pkg:npm/%40tailwindcss/language-server@0.16.0` | `pkg:npm/%40tailwindcss/language-server@0.16.0` |
| `typescript-language-server` | `pkg:npm/typescript-language-server@6.0.2` | `pkg:npm/typescript-language-server@6.0.2` |
| `yaml-language-server` | `pkg:npm/yaml-language-server@2.0.0` | `pkg:npm/yaml-language-server@2.0.0` |

The cached registry advertises JDTLS **1.62.0**, while the installed receipt is **1.61.0**. Its update needs a separate Java compatibility check because the existing configuration hard-codes a JDK and platform path. Other matching receipts only establish agreement with this cached registry snapshot.

Project-local TypeScript stays owned by each project's package manager. The dotfiles choose the matching language-server architecture; they do not upgrade project dependencies. External formatters, the Tree-sitter CLI, Go/JDK installations, and clipboard tools are also separate from the Lazy lockfile.

## Deprecations and remaining compatibility work

A fresh startup with the selected stable plugins emits a `vim.tbl_flatten` deprecation warning. The selected DAP/DAP UI stable sources still call that deprecated helper. Use `:checkhealth vim.deprecated` to identify upstream call sites. This is not hidden by a monkey patch and does not justify claiming that every upstream stable release is already free of deprecated Neovim APIs.

The broad parser refresh also reported that the previously installed `tmux` language has no parser definition in the selected upstream revision; its existing parser binary was retained.

The Java runtime/formatter paths, test-bundle glob, custom parser queue, and mapping overlaps are documented in the [plugin review](plugin-review.md). Preserving those workflows in this pass does not mean the follow-up improvements are finished.

## Validation performed

- All installed plugin HEADs match the 36 lockfile entries.
- All 35 active plugin specifications/dependencies remain present; resolved options and key definitions were compared with the baseline.
- Full startup and explicit loading of all plugins pass, including checks for APIs used by Java, Gitsigns, Conform, Telescope, Blink, and DAP.
- Live TypeScript 5, 6, and 7 workspaces pass completion, hover, definition, rename, code-action, formatting, and diagnostic requests in one session with exactly one TypeScript client per buffer.
- Server-selection checks cover missing, broken, unparseable, and slow compilers; caching; global compiler exclusion; and Deno exclusion.
- Representative Lua, TypeScript/TSX, JavaScript, Go, JSON, HTML, and Markdown parsers were refreshed and successfully produced syntax trees.
- Removing ineffective Flash search/label overrides was checked against the prior effective defaults; search and label behavior remain the same.
- Lua formatting and local Markdown links/anchors pass validation.

Actual Java server/test/debug sessions, browser preview output, and every language's external toolchain still need hands-on workflow checks. Those are not implied by the startup/API checks.

## Keep the setup current

1. Read the relevant plugin changelog or release notes before updating a major version.
2. Use `:Lazy check` to inspect available plugin updates. `:Lazy update` follows the configured version policy; `:Lazy restore` reproduces the recorded lockfile.
3. Update Tree-sitter parsers with the plugin and verify highlighting/indentation in your usual languages.
4. Inspect `:Mason` independently for tool updates. Verify runtime requirements before upgrading a Java server or debug adapter.
5. Run `:checkhealth vim.deprecated`, `:checkhealth vim.lsp`, `:ConformInfo`, and the workflows touched by the update.
6. Commit a working lockfile and refresh this dated report when deliberately auditing versions again.

Do not use “latest” as a substitute for testing the selected revisions together.
