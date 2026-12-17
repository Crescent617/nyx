{ config, pkgs, fonts, lib, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  preferUnstable = name: if pkgs ? unstable then pkgs.unstable."${name}" else pkgs."${name}";
in
{
  home.packages = with pkgs; [
    # Terminal Utilities
    unzip
    htop
    btop
    starship # The minimal, blazing-fast, and infinitely customizable prompt for any shell!
    todo-txt-cli
    gomi # A command-line trash can for Linux
    zoxide # A faster way to navigate your filesystem
    jq # A lightweight and flexible command-line JSON processor
    jqp # jq with a terminal UI
    yq-go # A lightweight and portable command-line YAML processor
    atuin # A shell history assistant that helps you find and reuse commands
    boxes # A command-line tool for creating ASCII art boxes around text
    tree-sitter # A CLI for parsing and analyzing source code
    asciinema # A tool for recording and sharing terminal sessions
    watchexec # A tool for watching files and executing commands when they change
    miniserve # A tiny web server for static files
    yadm
    (preferUnstable "just") # A handy way to save and run project-specific commands
    ast-grep # A command-line tool for parsing and analyzing source code with AST
    zip
    p7zip
    croc # A tool for sending files and folders securely and easily
    tmux
    (preferUnstable "zellij") # tmux-like written in rust
    (preferUnstable "neovim")
    (preferUnstable "python3")
    (preferUnstable "nodejs")

    # Git Tools
    git
    lazygit
    delta # A syntax-highlighter for git and diff output
    git-lfs
    (preferUnstable "git-extras")
    git-open
    tig # A command-line tool for browsing git repositories
    gh # GitHub CLI
    fzf-git-sh # fzf git shortcuts

    # docker
    lazydocker
    ctop

    # Search & Navigation
    fzf
    ripgrep
    fd # A simple, fast and user-friendly alternative to 'find'
    yazi # A command-line tool for managing and navigating your filesystem
    television # like fzf but for your terminal
    clipse # A command-line tool for managing clipboard history
    lnav # A log file navigator
    xan # A csv-process cli

    # System Tools
    duf # Disk Usage/Free Utility
    dust # A more intuitive version of du in rust
    tree
    gping
    bottom # A cross-platform graphical process/system monitor with a customizable interface and a multitude of features
    progress # Coreutils progress viewer
    hyperfine # A command-line benchmarking tool
    fastfetch # A command-line system information tool written in Rust
    ncdu # A disk usage analyzer with an ncurses interface
    bat # A cat clone with wings

    # Network & Web Tools
    whois
    pup # HTML parsing tool
    httpie # A user-friendly command-line HTTP client for the API era
    mycli # A command-line interface for MySQL with autocompletion and syntax highlighting
    pgcli # A command-line interface for PostgreSQL with autocompletion and syntax highlighting
    rustscan # A fast, simple and powerful network scanner
    aria2 # A download utility for HTTP/HTTPS, FTP, SFTP, BitTorrent and Metalink
    tshark # capture and analyze network packets
    termshark # terminal-based version of Wireshark
    grpcurl # A command-line tool for making gRPC requests
    tcpdump # A command-line packet analyzer
    socat
    netcat
    gost # A simple, fast and secure tunnel for TCP/UDP/HTTP/SOCKS5/SSH/WebSocket

    # Document & Content Tools
    zk # A CLI for Zettelkasten note taking
    glow # Render markdown on the CLI, with pizzazz!
    pandoc # Universal document converter (fetch skill 依赖)
    chafa # Image-to-text converter supporting ANSI, ASCII and HTML
    imagemagick

    # Media
    ffmpeg

    # Development Tools
    k9s
    process-compose
    pnpm
    bun # A fast all-in-one JavaScript runtime
    grpcui
    hey # http performance benchmarking tool
    cargo-edit # A cargo subcommand to manage dependencies from the command line
    cargo-autoinherit # A cargo subcommand to automatically inherit dependencies from other Cargo.toml files
    sqlite
    (preferUnstable "usql") # A universal command-line interface for SQL databases, with autocompletion and syntax highlighting
    (preferUnstable "protobuf")

    # devenv # A tool for managing development environments 不太 UNIX 哲学，功能过于复杂，暂时不使用
    # Nix
    nix-search-cli
    nix-search-tv

    # Lang
    (preferUnstable "go")
    (preferUnstable "rustup")
    (preferUnstable "zig")

    # misc
    # pokeget-rs # A command-line Pokémon card collector and manager
    starsheep
    duckdb # An in-process SQL OLAP database management system
    xan # A command-line application for processing csv
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    GOPROXY = lib.mkDefault "https://goproxy.cn";
    FZF_DEFAULT_OPTS = "--color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9 --color=fg+:#f8f8f2,bg+:#44475a,hl+:#bd93f9 --color=info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6 --color=marker:#ff79c6,spinner:#ffb86c,header:#6272a4";
    RUSTUP_DIST_SERVER = "https://rsproxy.cn";
    RUSTUP_UPDATE_ROOT = "https://rsproxy.cn/rustup";
    # fix: https://github.com/tauri-apps/tauri/issues/7910
    WEBKIT_DISABLE_DMABUF_RENDERER = "1";
    UV_DEFAULT_INDEX = "https://mirrors.ustc.edu.cn/pypi/simple";
    ZK_NOTEBOOK_DIR = "$HOME/notes";
    GOOSE_DISABLE_KEYRING = 1;
    CGO_ENABLED = 1;
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/my-busybox/bin"
    "$HOME/go/bin"
    "$HOME/.cargo/bin"
  ];

  systemd.user.services.yomi-daemon = {
    Unit = {
      Description = "Yomi daemon";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      ExecStart = "${pkgs.yomi-app}/bin/yomi daemon start";
      Restart = "on-failure";
      RestartSec = 3;
      # Full NixOS PATH: user session paths + wrappers + all nix profiles + system
      Environment = [
        "PATH=%h/.local/bin:%h/my-busybox/bin:%h/go/bin:%h/.cargo/bin:/run/wrappers/bin:%h/.nix-profile/bin:/nix/profile/bin:%h/.local/state/nix/profile/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
      ];
    };
    Install.WantedBy = [ "default.target" ];
  };

  programs = {
    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      shellAliases = {
        v = "nvim";
        j = "z";
        trash = "gomi";
        lazypodman =
          "DOCKER_HOST=unix:///run/user/1000/podman/podman.sock lazydocker";
        lg = "lazygit";
        icat = "kitty +icat";
        t = "todo.sh";
        # yadm: a dotfile manager for git
        lazyyadm = "lazygit --git-dir=$HOME/.local/share/yadm/repo.git --work-tree=$HOME";
        ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}'";
        proxy-toggle = "source proxy-toggle.sh";
        nrs = "nix flake update nyx --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos";
        claude-yolo = " claude --dangerously-skip-permissions";
        # git
        gwtsw = "source gwtsw.sh";
        grbmb = "git rebase -i --autosquash $(git merge-base $(git_main_branch) HEAD)";
      };
      defaultKeymap = "emacs";
      oh-my-zsh = {
        enable = true;
        plugins = [
          "fancy-ctrl-z"
          "git"
          "git-extras"
          "gitignore" # gi command to generate .gitignore
          "golang"
          "helm"
          "kubectl"
          "sudo"
          "tmux"
        ];
      };
      initContent = ''
        command -v motd.sh &>/dev/null && motd.sh
        source ${pkgs.fzf-git-sh}/share/fzf-git-sh/fzf-git.sh

        # Starship or Starsheep prompt
        command -v starsheep &>/dev/null && eval "$(starsheep init zsh)"
        if [ $? -ne 0 ]; then
          eval "$(starship init zsh)"
        fi

        # Load .env file if exists
        if [ -f "$HOME/.env" ]; then
            set -a
            source "$HOME/.env"
            set +a
        fi
      '';
    };
    fzf.enable = true;
    atuin.enable = true;
    # starship.enable = true;
    zoxide.enable = true;
    yazi = {
      enable = true;
      shellWrapperName = "yy"; # keep legacy name (home.stateVersion < 26.05)
      plugins = {
        mount = pkgs.yaziPlugins.mount;
      };
      keymap = {
        mgr.prepend_keymap = [
          { on = "M"; run = "plugin mount"; }
        ];
      };
    };
    # pay-respects.enable = true; # like fuck command
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
