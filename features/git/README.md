## Git

> [!NOTE]
> Git wrappers are frequently unreliable for consistency of experience, see notes below.

I ship a wrapped git which can be useful.
The wrapped `git` package loads the shared defaults after the platform's system
config. Git still reads user and repository configuration as usual. Put
machine-local settings in `~/.gitconfig` or `$XDG_CONFIG_HOME/git/config`.

## Challenges

A wrapped git packages is not a consistent experience in nix.
The typical `mkShell` for all types of nix shells override this.

A more durable change is to set `$GIT_CONFIG_GLOBAL` and include any items you need in your path,
such as wrapping at the shell level and not git's package.
The traditional approach of linking your files is fine too.

## Design

The wrapper reads the [shared Git config](config/config). You can override its settings with Nix attributes.

```nix
flake.packages.${system}.git.override {
  settings = {
    "core.editor" = "hx";
    "commit.gpgSign" = false;
    "credential.helper" = [ "" "sops" ];
  };
}
```

## `git-credential-sops`

The helper supplies SOPS-protected tokens for HTTPS. It looks for a token scoped
to the repository, then the owner, then the host. SSH authentication is handled
by OpenSSH.

## Automatic GitHub deploy keys

`custom.git.deployKeys.enable` installs an SSH launcher on the Hjem session's
`PATH`. It selects a key by repository for GitHub fetches and pulls. Git, stock
Tack, and Nix can use it. Pushes and repositories without a deploy key use your
regular SSH configuration.

Register a read-only deploy key per repository. Put the private key at
`~/.ssh/deploy-keys/owner/repo` using lowercase names and no `.git` suffix. If
the matching key is loaded in `ssh-agent`, a public key at `owner/repo.pub`
also works. Every repository uses the same `github.com` hostname. The launcher
requires a trusted GitHub host key in `known_hosts`. [GitHub deploy keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys)

For a Git remote, use `git@github.com:owner/repo.git` or
`ssh://git@github.com/owner/repo.git`. To keep the HTTPS URLs already stored
in Git remotes, add this rule once in `~/.config/git/local.inc`. Git will open
these connections over SSH.

```gitconfig
[url "ssh://git@github.com/"]
    insteadOf = https://github.com/
```

For Tack, use `gh-ssh:owner/repo` or `git+ssh://git@github.com/owner/repo.git`
for pins that use deploy keys. The `github:` archive fetcher authenticates over
HTTPS and requires an HTTPS credential for private repositories.
