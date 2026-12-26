# Core shell-state helpers (shared commands live in ~/.local/bin,
# stowed from home/dot-local/bin)

# Activate a local Python virtualenv (replaces fish's `. .venv/bin/activate.fish`)
def --env "activate-venv" [path?: string] {
    let venv = ($path | default ".venv" | path expand)
    let bin = ($venv | path join "bin")
    if not (($bin | path type) == "dir") {
        print -e $"Error: virtualenv not found at ($venv)"
        return 1
    }
    $env.VIRTUAL_ENV = $venv
    $env.PATH = ($env.PATH | prepend $bin | uniq)
}
