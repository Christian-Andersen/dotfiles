# config.nu
#
# Ported from ~/.config/fish/config.fish (and conf.d/env.fish / functions/)

# ==============================================================================
# Shell Settings
# ==============================================================================
# fish: `set fish_greeting` (no banner)
$env.config.show_banner = false
$env.config.buffer_editor = "nvim"

# ==============================================================================
# Key Bindings
# ==============================================================================
# fish: bind \e\r 'clear; commandline -f execute' # Alt+Enter
$env.config.keybindings ++= [
    {
        name: alt_enter_clear_and_execute
        modifier: alt
        keycode: enter
        mode: [emacs, vi_normal, vi_insert, vi_visual, helix_normal, helix_select, helix_insert]
        event: [
            { send: clearscreen }
            { send: submit }
        ]
    }
]

# ==============================================================================
# Custom Commands
# ==============================================================================
const config_dir = ($nu.config-path | path dirname)
source ($config_dir | path join "functions/00-core.nu")
source ($config_dir | path join "functions/20-nav.nu")
source ($config_dir | path join "functions/30-system.nu")

# ==============================================================================
# Abbreviations (fish interactive abbr)
# ==============================================================================
$env.config.abbreviations = {
    a: "activate-venv"
    c: "clear; just check"
    cr: "clear; just check run"
    ci: "clear; just ci"
    cir: "clear; just ci run"
    d: "CUDA_VISIBLE_DEVICES="
    d0: "CUDA_VISIBLE_DEVICES=0"
    d1: "CUDA_VISIBLE_DEVICES=1"
    d2: "CUDA_VISIBLE_DEVICES=2"
    f: "git fetch --all --prune; git status"
    g: "lazygit"
    i: "uv run --with ipython -- ipython -i"
    j: "clear; just"
    k: "kill-jobs"
    lp: "lazypodman"
    l: "ls -l"
    la: "ls -al"
    cl: 'clear; cd $env.XDG_PROJECTS_DIR; ls -l $env.XDG_PROJECTS_DIR | sort-by modified -r'
    clg: 'clear; cd $env.XDG_PROJECTS_DIR; ls -l $env.XDG_PROJECTS_DIR | sort-by modified -r; git-check-sync'
    lsize: "ls -al | sort-by size -r"
    lt: "ls -al **/* | sort-by size -r"
    n: "ss -tulpn"
    p: "uv run --"
    q: "exit"
    r: "clear; just run"
    rge: 'rg "[\p{Emoji}--\p{Ascii}]"'
    s: "git status --verbose"
    t: "clear; just test"
    x: "chmod +x"
    y: "wl-copy"
    zl: "zellij list-sessions"
}

# ==============================================================================
# Shell Tools & Completions
# ==============================================================================
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
zoxide init nushell --cmd cd | save -f ($nu.data-dir | path join "vendor/autoload/zoxide.nu")
# zoxide init uses export def/alias; source it and wire up the aliases explicitly.
source ($nu.data-dir | path join "vendor/autoload/zoxide.nu")
alias cd = __zoxide_z
alias cdi = __zoxide_zi

# ==============================================================================
# External Completions (via fish)
# ==============================================================================
# Fish has a large built-in/vendor completion library, so delegate argument
# completion for external commands to it. From the Nushell cookbook:
# https://www.nushell.sh/cookbook/external_completers.html#fish-completer
let fish_completer = {|place|
    fish --command $"complete '--do-complete=($place.command | str replace --all "'" "\\'" | str join ' ')'"
    | from tsv --flexible --noheaders
    | rename value description
    | update value {|row|
        let value = $row.value
        let need_quote = ['\' ',' '[' ']' '(' ')' ' ' '\t' "'" '"' "`"] | any {$in in $value}
        if ($need_quote and ($value | path exists)) {
            let expanded_path = if ($value starts-with '~') {$value | path expand --no-symlink} else {$value}
            $'"($expanded_path | str replace --all "\"" "\\\"")"'
        } else {$value}
    }
}
$env.config.completions.external.completer = $fish_completer
