# env.nu
#
# Ported from ~/.config/fish/config.fish and ~/.config/fish/conf.d/env.fish

# ==============================================================================
# Environment Variables & Paths
# ==============================================================================
$env.EDITOR = "nvim"
$env.VISUAL = "nvim"
$env.DE = "generic"
$env.GOPATH = ($nu.home-dir | path join ".local/share/go")

# Projects directory. home-manager sets XDG_PROJECTS_DIR; fall back to ~/c
# for shells that don't get it (envs without home-manager, e.g. the dev image).
# Layout: flat <repo> dirs, one checkout per repo; extra branches, only when
# needed, as sibling <repo>@<branch> worktrees.
if ($env.XDG_PROJECTS_DIR? | is-empty) {
    $env.XDG_PROJECTS_DIR = ($nu.home-dir | path join "c")
}

# Add paths only if they exist to keep PATH clean.
let extra_paths = [
    ($nu.home-dir | path join ".local/bin")
    ($nu.home-dir | path join ".local/share/pnpm/bin")
    ($nu.home-dir | path join ".cargo/bin")
    ($env.GOPATH | path join "bin")
]
for p in $extra_paths {
    if (($p | path type) == "dir") and ($p not-in $env.PATH) {
        $env.PATH = ($env.PATH | append $p)
    }
}

# Linuxbrew shellenv, if brew is installed.
let brew = "/home/linuxbrew/.linuxbrew/bin/brew"
if ($brew | path exists) {
    for line in (^$brew shellenv | lines) {
        let parsed = ($line | parse 'export {name}="{value}";')
        if ($parsed | is-not-empty) {
            let name = ($parsed | get 0.name)
            let value = ($parsed | get 0.value
                | str replace -a '${PATH+:$PATH}' $":($env.PATH | str join ':')"
                | str replace -a '${MANPATH+:$MANPATH}' (if ($env.MANPATH? | is-not-empty) { $":$env.MANPATH" } else { "" })
                | str replace -a '${INFOPATH:-}' ($env.INFOPATH? | default "")
            )
            if $name == "PATH" {
                $env.PATH = ($value | split row ':' | where { |p| $p | is-not-empty } | uniq)
            } else {
                load-env { $name: $value }
            }
        }
    }
}

# From conf.d/env.fish
$env.NVIM_THEME = "tokyonight-night"
$env.DOCKER_HOST = $"unix://($env.XDG_RUNTIME_DIR? | default '')/podman/podman.sock"
# Secrets such as HF_TOKEN come from the inherited environment (fish conf.d/env.fish).
