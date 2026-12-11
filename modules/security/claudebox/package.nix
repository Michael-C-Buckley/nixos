# Claude Code wrapped in agent-sandbox.nix (bubblewrap on Linux, Seatbelt on
# macOS). The sandbox scopes itself to the directory it is launched from.
#
# Every knob below the first block is overridable, e.g.
#   localClaudeSandboxed.override { allowNix = true; }
{
  lib,
  pkgs,
  inputs,
  claude-code,
  coreutils,
  localGit,
  outName ? "claude",
  # Extra tools on the agent's PATH, on top of commonTools and the flake shell
  extraPackages ? [ ],
  # Let the agent run nix commands through the host daemon. The launcher
  # refuses if you are in the daemon's trusted-users.
  allowNix ? false,
  # Merged over the default domain allowlist; set a domain to null to drop it
  extraDomains ? { },
  # Runtime path (not a store path) to a file holding a token from
  # `claude setup-token`, e.g. a sops secret under /run/secrets. Read on the
  # host at launch. Leave null to use the login stored in ~/.claude.
  oauthTokenFile ? null,
  extraEnv ? { },
  extraRwDirs ? [ ],
  maskedFiles ? [ ],
  maskedDirs ? [ ],
}:
let
  sandbox = import inputs.agent-sandbox { inherit pkgs; };

  readOnly = [
    "GET"
    "HEAD"
  ];

  # The sandbox has no SSH keys, sops keys or signing key, so strip what
  # depends on them. Pushes fall back to HTTPS, which fails without a token.
  git = localGit.override {
    settings = {
      "commit.gpgSign" = false;
      "tag.gpgSign" = false;
      "user.signingkey" = null;
      "credential.helper" = null;
      "url.git@github.com:.pushInsteadOf" = null;
    };
  };

  # Swap the plain git in commonTools for the configured one
  commonTools = lib.filter (p: lib.getName p != "git") sandbox.commonTools;
  # TODO: fix this
  flakeShell = import ../../../lib/flake-shell-packages.nix pkgs;

  allowedDomains = lib.filterAttrs (_: v: v != null) (
    {
      "anthropic.com" = "*";
      "claude.com" = "*";
      "claude.ai" = "*";
      # Read-only so the agent can browse sources but not write to GitHub
      "github.com" = readOnly;
      "githubusercontent.com" = readOnly;
    }
    // lib.optionalAttrs allowNix {
      "nixos.org" = readOnly;
    }
    // extraDomains
  );
in
sandbox.mkSandbox {
  inherit
    outName
    allowNix
    allowedDomains
    maskedFiles
    maskedDirs
    ;
  pkg = claude-code;
  binName = "claude";

  allowedPackages = [ git ] ++ commonTools ++ flakeShell ++ extraPackages;

  # The nix daemon is reached over an AF_UNIX socket
  allowUnixSockets = allowNix;

  rwDirs = [
    "$HOME/.claude"
  ]
  ++ lib.optionals allowNix [
    "$HOME/.cache/nix"
    "$HOME/.config/nix"
    "$HOME/.local/share/nix"
  ]
  ++ extraRwDirs;

  # Values are shell expressions, expanded on the host at launch, so secrets
  # never land in the store
  env = {
    # Keeps .claude.json inside the rwDir; see the agent-sandbox README
    CLAUDE_CONFIG_DIR = "$HOME/.claude";
  }
  // lib.optionalAttrs (oauthTokenFile != null) {
    CLAUDE_CODE_OAUTH_TOKEN = "$(${coreutils}/bin/cat ${lib.escapeShellArg oauthTokenFile})";
  }
  // lib.optionalAttrs allowNix {
    NIX_CONFIG = "experimental-features = nix-command flakes pipe-operators";
  }
  // extraEnv;
}
