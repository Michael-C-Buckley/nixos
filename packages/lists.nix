pkgs: with pkgs; {
  base = [
    age
    bat
    localComview
    duf
    dust
    eza
    fd
    file
    fzf
    git
    jq
    mosh
    nh
    nix-graph
    nix-tree
    ripgrep
    socat
    sops
    starship
    tmux
    tig
    tmux
    vim
    yazi
    zoxide
    (callPackage ./ns { })
  ]
  ++ (pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux (
    with pkgs;
    [
      alacritty.terminfo
      kitty.terminfo
      ghostty.terminfo
      tmux.terminfo
    ]
  ));

  dev = [
    git
    tig
    localComview
    gh
    lazygit
    delta
    difftastic
    claude-code
    pi-coding-agent
    codex
  ];

  # Tooling for working on this flake. The dev shell and the lefthook
  # pre-commit jobs both rely on it, so the agent sandbox shares it too.
  flakeShell = [
    deadnix
    lefthook
    mdformat
    nil
    nixfmt
    selene
    shellcheck-minimal
    statix
    stylua
    taplo
    treefmt
    typos
    yamllint
  ];

  yubikey = [
    yubikey-manager
    age-plugin-yubikey
    age
    libfido2
    yubico-piv-tool
    libp11
  ];
}
