# Directory/file navigation wrappers that must change the calling shell's cwd
# (other commands live in ~/.local/bin, from home/dot-local/bin)

def --env m [target: string] {
    ^mkdir -p $target
    cd $target
}

def --env tmp [] {
    let tmp_dir = (^mktemp -d -t 'tmp-XXXXXX' | str trim)
    if ($tmp_dir | is-not-empty) {
        print $"Created and changing to: ($tmp_dir)"
        cd $tmp_dir
    } else {
        print -e "Error: Could not create a temporary directory."
        return 1
    }
}

def --env b [...args: string] {
    let tmp = (^mktemp -t "yazi-cwd.XXXXXX" | str trim)
    ^yazi ...$args $"--cwd-file=($tmp)"
    let cwd = (open --raw $tmp | split row "\0" | first | str trim)
    ^rm -f -- $tmp
    if ($cwd != $env.PWD) and (($cwd | path type) == "dir") {
        cd $cwd
    }
}
