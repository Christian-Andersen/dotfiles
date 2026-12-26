# Shell-native system helpers (shared commands live in ~/.local/bin)

def "?" [...query: string] {
    ^google-search ...$query
}

def "??" [...query: string] {
    ^google-search --ai ...$query
}

def "kill-jobs" [] {
    let pids = (job list | get pids | flatten | where { |p| $p != null })
    if ($pids | is-not-empty) {
        ^kill -9 ...$pids
    }
}
