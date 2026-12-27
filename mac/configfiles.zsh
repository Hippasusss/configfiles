# configfiles shell setup for macOS.
# Sourced from ~/.zshrc through the "configfiles" marker block added by install.sh.
# Ported from Microsoft.PowerShell_profile.ps1.

# Prompt theme
if command -v oh-my-posh >/dev/null 2>&1; then
    export POSH_THEME="$HOME/.theme.omp.json"
    eval "$(oh-my-posh init zsh --config "$POSH_THEME")"
fi

# Smarter cd
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# Aliases, guarded so a missing tool never breaks the shell
command -v aichat >/dev/null 2>&1 && alias ai='aichat'
command -v lazygit >/dev/null 2>&1 && alias lz='lazygit'

# opencode: resume the last session in this directory by default; --continue
# falls back to a new session when the directory has none. Subcommands and
# help/version print their own output and pass through unchanged.
if command -v opencode >/dev/null 2>&1; then
    opencode() {
        case "${1:-}" in
            "")
                command opencode --continue
                ;;
            upgrade|update|uninstall|acp|api|auth|debug|mcp|models|pair|plugin|reload|run|serve|service|session|stats|machine|mini|-h|--help|-v|--version|--wizard|--completions)
                command opencode "$@"
                ;;
            *)
                command opencode --continue "$@"
                ;;
        esac
    }
fi

# ff [path]: pick a directory with fd + fzf and cd into it
ff() {
    local base selection
    base=$(cd "${1:-.}" && pwd) || return 1
    selection=$(fd -t d -H --base-directory "$base" | fzf) || return 0
    [[ -n "$selection" ]] && cd "$base/$selection"
}

# fff [-s] [path]: pick a file with fd + fzf and open it in nvim
#   -s  cd to the file's directory before opening
fff() {
    local sl=0
    if [[ "${1:-}" == "-s" ]]; then
        sl=1
        shift
    fi

    local base selection full
    base=$(cd "${1:-.}" && pwd) || return 1
    selection=$(fd -t f -H --base-directory "$base" | fzf) || return 0
    [[ -z "$selection" ]] && return 0

    full="$base/$selection"
    if (( sl )); then
        cd "${full:h}" || return 1
        nvim "${full:t}"
    else
        nvim "$full"
    fi
}

# History: large, deduplicated and shared across terminals. Feeds Ctrl+R
# history search and inline autosuggestions.
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

# Tab completion: complete on Tab, cycle matches on repeated Tab.
# Homebrew completions live outside the system fpath, so add them first.
if command -v brew >/dev/null 2>&1; then
    for _dir in "$(brew --prefix)/share/zsh/site-functions" "$(brew --prefix)/share/zsh-completions"; do
        [[ -d "$_dir" ]] && fpath=("$_dir" $fpath)
    done
    unset _dir
fi
autoload -Uz compinit && compinit
setopt menu_complete

# Completion menu: arrow-key navigable, case- and separator-insensitive,
# coloured entries with descriptions.
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# Vi mode, matching PSReadLine's EditMode Vi
bindkey -v
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# Fuzzy finding with fzf. fd supplies the file and directory lists:
#   Ctrl+T   fuzzy file search, inserts the selected path
#   Alt+C    fuzzy directory search, cd into the selected directory
#   Ctrl+R   fuzzy history search
#   **<Tab>  fuzzy completion, e.g. nvim **<Tab>, cd **<Tab>, ls **<Tab>
if command -v fzf >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    export FZF_DEFAULT_OPTS='--height=60% --layout=reverse --border --info=inline'
    _fzf_shell="$(brew --prefix fzf 2>/dev/null)/shell"
    [[ -r "$_fzf_shell/completion.zsh" ]] && source "$_fzf_shell/completion.zsh"
    [[ -r "$_fzf_shell/key-bindings.zsh" ]] && source "$_fzf_shell/key-bindings.zsh"
    unset _fzf_shell
fi

# Fish-style autosuggestions
if [[ -r "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# cd and ls complete from the filesystem only: no inline history hints and
# Tab never accepts a history suggestion for them.
_is_file_command() {
    local line="${BUFFER#"${BUFFER%%[![:space:]]*}"}"
    [[ "$line" == cd || "$line" == ls || "$line" == cd[[:space:]]* || "$line" == ls[[:space:]]* ]]
}

# Suppress the grey inline history hint while the command line is cd or ls.
if (( $+functions[_zsh_autosuggest_suggest] )) && (( ! $+functions[_zsh_autosuggest_suggest_orig] )); then
    functions[_zsh_autosuggest_suggest_orig]="$functions[_zsh_autosuggest_suggest]"
    _zsh_autosuggest_suggest() {
        if _is_file_command; then
            POSTDISPLAY=
            return 0
        fi
        _zsh_autosuggest_suggest_orig "$@"
    }
fi

# Tab: for cd/ls always use completion (fzf for **<Tab>, otherwise the
# filesystem menu). For other commands accept the inline suggestion when one
# is showing, otherwise complete. Name starts with "_" so zsh-autosuggestions
# does not wrap the widget and clear POSTDISPLAY before it runs.
_tab-complete() {
    if ! _is_file_command && [[ -n "$POSTDISPLAY" && "$CURSOR" -eq "$#BUFFER" ]]; then
        zle autosuggest-accept
    elif (( $+widgets[fzf-completion] )); then
        zle fzf-completion
    else
        zle expand-or-complete
    fi
}
zle -N _tab-complete && bindkey -M viins '^I' _tab-complete

# Shift+Tab cycles the completion menu backwards
bindkey -M viins '^[[Z' reverse-menu-complete

# Syntax highlighting goes last, after autosuggestions and widget setup
if [[ -r "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
