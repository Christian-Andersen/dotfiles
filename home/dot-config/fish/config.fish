# ~/.config/fish/config.fish
# This configuration is designed to be portable across different Linux systems.

# ==============================================================================
# Environment Variables & Paths
# ==============================================================================
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx DE generic
set -gx GOPATH $HOME/.local/share/go

# Projects directory. home-manager sets XDG_PROJECTS_DIR; fall back to ~/c
# for shells that don't get it (envs without home-manager, e.g. the dev image).
# Layout: flat <repo> dirs, one checkout per repo; extra branches, only when
# needed, as sibling <repo>@<branch> worktrees.
set -q XDG_PROJECTS_DIR; or set -gx XDG_PROJECTS_DIR $HOME/c

# Add paths only if they exist to keep PATH clean
set -l extra_paths \
    ~/.local/bin \
    ~/.local/share/pnpm/bin \
    ~/.cargo/bin \
    $GOPATH/bin

for p in $extra_paths
    test -d $p; and fish_add_path -g $p
end

if test -f "/home/linuxbrew/.linuxbrew/bin/brew"
    /home/linuxbrew/.linuxbrew/bin/brew shellenv | source
end

# ==============================================================================
# Key Bindings
# ==============================================================================
function fish_user_key_bindings
    bind \e\r 'clear; commandline -f execute' # Alt+Enter
end

# ==============================================================================
# Functions
# ==============================================================================
# Shared commands live in ~/.local/bin (home/dot-local/bin); only wrappers
# that need to change the calling shell's cwd stay here.

function ? --description 'Search Google with a query'
    google-search $argv
end

function ?? --description 'Search Google AI with a query'
    google-search --ai $argv
end

function b
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

function m --description 'Make directory (recursive) and change to it'
    set target $argv[1]
    mkdir -p $target && builtin cd $target
end

function tmp --description 'Create and cd into a temp directory'
    set -l tmp_dir (mktemp -d -t 'tmp-XXXXXX')
    if test -n "$tmp_dir"
        echo "Created and changing to: $tmp_dir"
        builtin cd "$tmp_dir"
    else
        echo "Error: Could not create a temporary directory." >&2
        return 1
    end
end

# ==============================================================================
# Interactive-only Configuration
# ==============================================================================
if status is-interactive
    set fish_greeting

    # --- Single Letter Abbreviations ---
    abbr -a a '. .venv/bin/activate.fish'
    abbr -a c 'clear; just check'
    abbr -a cr 'clear; just check run'
    abbr -a ci 'clear; just ci'
    abbr -a cir 'clear; just ci run'
    abbr -a d 'CUDA_VISIBLE_DEVICES='
    abbr -a d0 'CUDA_VISIBLE_DEVICES=0'
    abbr -a d1 'CUDA_VISIBLE_DEVICES=1'
    abbr -a d2 'CUDA_VISIBLE_DEVICES=2'
    abbr -a f 'git fetch --all --prune; git status'
    abbr -a g lazygit
    abbr -a i 'uv run --with ipython -- ipython -i'
    abbr -a j 'clear; just'
    abbr -a k 'kill -9 (jobs -p)'
    abbr -a lp lazypodman
    abbr -a l 'eza --long --header --group --git'
    abbr -a ls eza
    abbr -a la 'eza --all --long --header --group --git'
    abbr -a cl 'clear; cd $XDG_PROJECTS_DIR && eza --long --group --header --git-repos --sort=date $XDG_PROJECTS_DIR'
    abbr -a clg 'clear; cd $XDG_PROJECTS_DIR && eza --long --group --header --git-repos --sort=date $XDG_PROJECTS_DIR && git-check-sync'
    abbr -a lsize 'eza --all --long --header --group --git --total-size --sort=size'
    abbr -a lt 'eza --tree --long --header --group --git --total-size --sort=size'
    abbr -a n 'ss -tulpn'
    abbr -a p 'uv run --'
    abbr -a q exit
    abbr -a r 'clear; just run'
    abbr -a rge 'rg "[\p{Emoji}--\p{Ascii}]"'
    abbr -a s 'git status --verbose'
    abbr -a t 'clear; just test'
    abbr -a x chmod +x
    abbr -a y wl-copy
    abbr -a zl 'zellij list-sessions'

    # Global aliases for help
    abbr -a --position anywhere -- --help '--help | bat -plhelp'

    # --- Shell Tools & Completions ---
    # Sourced directly, assuming these commands are always present.
    zoxide init fish --cmd cd | source
    starship init fish | source
end
