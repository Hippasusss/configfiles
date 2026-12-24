# configfiles

Dotfiles for Neovim, Windows Terminal, VS Code Vim, PowerShell, Oh My Posh and zsh.

## Layout

| Path | Platform | Contents |
| --- | --- | --- |
| `common/` | both | `init.lua` (Neovim config), `.theme.omp.json` (Oh My Posh theme) |
| `mac/` | macOS | `install.sh`, `.zshrc`, `.tmux.conf`, `configfiles.zsh` |
| `windows/` | Windows | `install.ps1`, `_vsvimrc`, `Microsoft.PowerShell_profile.ps1`, `settings.json` |

## macOS

```sh
./mac/install.sh              # link Neovim config, theme, zshrc and shell file (default)
./mac/install.sh --all        # everything: links, brew packages, nvim repos, plugins
./mac/install.sh --dry-run    # print what would happen without changing anything
```

| Flag | What it does |
| --- | --- |
| `--links` | Creates `~/vimfiles/{session,after,back}` and symlinks `common/init.lua`, `common/.theme.omp.json`, `mac/.zshrc`, `mac/.tmux.conf`, `mac/configfiles.zsh`, plus the DeepSeek balance plugin when `~/Projects/plugins/opencode/deepseekBalance` exists. Default when no flag is given. |
| `--brew` | Installs everything from `install.ps1`'s `$InstallArray` that isn't already present. Formulas: `neovim`, `tree-sitter-cli`, `cmake`, `node`, `python`, `llvm`, `curl`, `git`, `oh-my-posh`, `fzf`, `ripgrep`, `bat`, `opencode`, `fd`, `lazygit`, `zoxide`, `aichat`, `zsh-autosuggestions`, `tmux`. Casks: `godot-mono`, `blender`, `iterm2`, `reaper`. |
| `--plugins` | Clones or fast-forwards `easypeasy` and `diyank` in `~/Projects/nvim` (required by `init.lua`). |
| `--nvim` | Runs `vim.pack.update()` and installs the Treesitter parsers. |
| `--all` | All of the above, in that order. |

`.zshrc` is symlinked too, so shell startup is versioned: it sets `PATH` and sources `~/.config/configfiles.zsh` (oh-my-posh, zoxide, aliases, `ff`/`fff`, tab completion, autosuggestions).

### tmux

`mac/.tmux.conf` is symlinked to `~/.tmux.conf`. The `Ctrl+b` prefix and tmux's stock bindings are kept; the keys below work without a prefix.

| Key | Action |
| --- | --- |
| `Alt+h` / `Alt+l` | Previous / next window (tab) |
| `Alt+n` | New window (tab), in the current directory |
| `Alt+q` | Kill window (tab) |
| `Alt+Shift+H` / `Alt+Shift+L` | Pane left / right |
| `Alt+j` / `Alt+k` | Pane down / up |
| `Alt+v` / `Alt+s` | Split side by side / stacked, in the current directory |
| `Alt+b` | Toggle the status bar |
| `Ctrl+b r` | Reload the config |

The Option/Alt keys only reach tmux when the terminal sends them as Meta: iTerm2 → Settings → Profiles → Keys → Left Option Key → `Esc+`, or macOS Terminal → "Use Option as Meta key".

### OpenCode

The sidebar balance plugin lives in its own repo at `~/Projects/plugins/opencode/deepseekBalance` and is symlinked to `~/.config/opencode/plugins/deepseek-balance` by `--links` (skipped with a note when that repo is absent). It adds a `DeepSeek $12.34` row to the session sidebar showing the account balance from `GET /user/balance`; OpenCode's own number is the cost of the current session, while this one is the money left on the account. It fetches on load and after each completed turn (no polling), and shows `--` when the key is missing or the request fails. No `cli.json` entry is required — OpenCode discovers `<global-config>/plugins/<name>/tui.tsx`.

`mac/configfiles.zsh` defines an `opencode` shell function so bare `opencode` (or `opencode <dir>`) resumes the most recently active session in that directory with `--continue`, falling back to a new session when there is none. Subcommands such as `opencode run`, `opencode session`, `opencode mcp` and `--help`/`--version` pass through unchanged.

`windows/settings.json` is Windows Terminal configuration and is not used on macOS. `windows/_vsvimrc` and `windows/Microsoft.PowerShell_profile.ps1` are only linked on machines running VS Code Vim or `pwsh`.

### Windows-to-macOS package mapping

| `install.ps1` package | macOS |
| --- | --- |
| `Microsoft.WindowsTerminal` | `iterm2` cask |
| `cURL.cURL` | `curl` formula |
| `GnuWin32.Tar` | skipped — macOS ships `tar` |
| `Microsoft.PowerShell` | skipped — not used on this machine |
| `Microsoft.VisualStudio.Community` | skipped — no Homebrew equivalent |

Everything else keeps its name (`Neovim.Neovim` → `neovim`, `nodejs` → `node`, `python3` → `python`, etc.).

## Secrets

`init.lua` reads the CodeCompanion API key from `~/.secret/keys.json`:

```json
{ "deepseek_api_key": "..." }
```

That file is intentionally not managed by this repo. The OpenCode sidebar balance plugin prefers the DeepSeek credential stored in OpenCode and only falls back to this file when OpenCode has none.

## Windows

```powershell
.\windows\install.ps1 -All
```

Or run individual switches: `-Winget`, `-Links`, `-Plugins`, `-Nvim`. The script resolves its sources relative to the repo root, so it can be launched from anywhere.
