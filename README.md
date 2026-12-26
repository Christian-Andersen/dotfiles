# dotfiles

    # Fresh Arch install + dotfiles. Run with: bash README.md
    set -euo pipefail
    cd "$(dirname "$0")"
    sudo pacman --needed --noconfirm -Syyu \
        base \
        base-devel \
        bat \
        bat-extras \
        btop \
        cargo-audit \
        chromium \
        cmake \
        curl \
        eza \
        fd \
        fish \
        fzf \
        ghostscript \
        git \
        go \
        hyperfine \
        imagemagick \
        just \
        lazydocker \
        lazygit \
        libghostty-vt \
        lldb \
        luarocks \
        man-db \
        mermaid-cli \
        neovim \
        ninja \
        noto-fonts-emoji \
        nushell \
        npm \
        parallel \
        pnpm \
        prek \
        python-pip \
        ripgrep \
        rustup \
        shellcheck \
        starship \
        stow \
        sudo \
        tectonic \
        tldr \
        tree-sitter-cli \
        unzip \
        uv \
        wget \
        wl-clipboard \
        xdg-utils \
        yazi \
        zellij \
        zig \
        zoxide
    rustup set profile minimal
    rustup default stable
    rustup component add rust-src clippy rustfmt
    mkdir -p ~/.config/fish
    # --no-folding keeps ~/.config and ~/.local/bin as real directories with
    # per-file symlinks, so local tools (uv, fish functions, nvim) don't write
    # into the repo on a fresh machine.
    stow --dotfiles --no-folding --target "$HOME" home
    # Populate the neovim submodule so nvim-update can build from master.
    git submodule update --init neovim
    # Lint the shared scripts: prek -c prek.toml run -a
