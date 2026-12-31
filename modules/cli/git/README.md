## Git

I ship a wrapped git which can be useful.
The wrapped `git` package loads the shared defaults after the platform's system
config. Git still reads user and repository configuration as usual. Put
machine-local settings in `~/.gitconfig`. With Hjem, Home Manager or Rootbeer,
you can also use `~/.config/git/local.inc`.

## Design

[Shared defaults](config/common.inc) cover editing, branches, merges and
rebases. [Hjem and wrapper settings](config/config) add my personal identity,
signing, Comview and SOPS. [Home Manager](home.nix) and
[Rootbeer](config/rootbeer.inc) leave identity, credentials and signing to
the machine. Rootbeer also uses Delta. All three home configs include
`local.inc` last.

The Nix wrapper combines the shared and Nix settings at build time. You can
override its settings with Nix attributes.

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

> [!NOTE]
> This is largely bot written, though I do use it and it works as described.
> It should work for you too, but as always, use at your own caution.

The helper supplies SOPS-protected tokens for HTTPS. It looks for a token scoped
to the repository, then the owner, then the host. SSH authentication is handled
by OpenSSH.

Install the encrypted JSON files available to a machine under
`~/.config/git/credentials.d/` as `*.enc.json`. The helper applies the same
repository, owner, and host precedence across all of them. It refuses a request
when two files match at the same priority. A file named `legacy.enc.json` has
lower priority than other files at the same scope. If the directory is absent,
the helper reads the original `~/.config/git/credentials.enc.json`.

Use `sops edit` on the source file and add `username` and `token` to the host,
owner, or repository entry. For work credentials on a shared forge such as
`github.com`, put the token under `owners` or `repositories` so it applies to
that work organization or repository. Use
`git-credential-sops explain https://github.com/OWNER/REPO` to check routing
without decrypting, or add `--file FILE` before the URL to inspect a single file.

SSH is handled as well, but differently.
Keys are not checked into the sops file, but searched for on the filesystem.
Instructions to follow.

## Automatic GitHub deploy keys

`programs.git.deployKeys.enable` installs an SSH launcher on the Hjem session's
`PATH`. It selects a key by repository for GitHub fetches, pulls, and pushes.
Git, stock Tack, and Nix can use it.

Register a deploy key per repository. Enable **Allow write access** on GitHub
for keys used to push. Put the private key at
`~/.ssh/deploy-keys/owner/repo` using lowercase names and no `.git` suffix. The
launcher tries the private key with the agent disabled. OpenSSH may prompt for
its passphrase. If the private key is missing, unreadable, or refused during SSH
authentication, the launcher checks the agent for a key matching
`owner/repo.pub` and tries that identity first. Without a `.pub` file, OpenSSH
can match an agent key using the public half of the private key file. If there
is no match or GitHub refuses it, the launcher falls back to your regular SSH
configuration and its agent settings. Host verification failures and errors
from the remote Git command end the operation.
The launcher requires a trusted GitHub host key in `known_hosts`. [GitHub deploy keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys)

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
