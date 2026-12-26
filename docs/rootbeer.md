# Rootbeer on Debian

The `base` profile manages my CLI environment on non-NixOS Linux. It needs no
Nix installation. NixOS and macOS stop before declaring any operations.
The login shell, desktop and SSH agent stay under the host's control.

## First install

Install Git, curl, tar and CA certificates on the host, then follow the
[Rootbeer installation guide](https://rbpkg.com/guide/getting-started).
Rootbeer needs a one-time setup of its shared store under `/opt/rb`.
Use the default `~/.config` location for these dotfiles.

Start from the root of this checkout. Keep it in place since the links point
back here. If `~/.config/rootbeer` already holds the old checkout, move it
aside first. If `~/.config/nvim` links to the old repository, move that link
aside too so Neovim gets a writable directory of its own.

```sh
eval "$("/opt/rb/profiles/$(id -u)/user/bin/rb" env)"
rb init "$PWD"
rb apply --dry-run
rb apply --locked
eval "$(rb env)"
zsh -l
```

Review the preview and back up conflicting dotfiles before applying. The
checked-in lock covers x86-64 Linux. Other supported architectures need
`rb apply` once to resolve their packages. Use `rb update` to refresh versions.

Zsh loads the Rootbeer environment, shared aliases and abbreviations, and
Starship. The first interactive shell downloads zcomet and its plugins.
Neovim uses `vim.pack` and builds missing Tree-sitter parsers with a system
compiler or Zig. Allow network access on first launch. The Neovim lock is
copied only if missing, so subsequent plugin updates stay in the home directory.

## Work identity

Git uses Delta and requires an explicit identity. Set it in the machine-local
include before committing, unless it is already configured elsewhere.

```sh
git config --file ~/.config/git/local.inc user.name "Your Name"
git config --file ~/.config/git/local.inc user.email "you@example.org"
git config --show-origin --get user.email
```

Add any work signing or credential settings there too. The Rootbeer config
doesn't enable the Nix credential helper, GitHub URL rewrite or personal key.

## Adding features

[init.lua](../init.lua) checks `--profile`, then a Git-ignored `.profile` in the
checkout, then defaults to `base`. This is currently the only profile.
For extra tools on one machine use, for example, `rb use kubectl yq`.
Rootbeer reconciles the lock with the selected packages, so changing that
set between profiles would also change the tracked lock.

Add a feature's `rootbeer.lua` to the [base preset](../modules/presets/base/rootbeer.lua)
with `require("modules/<group>/<feature>/rootbeer")`. The
[link helper](../lib/rootbeer.lua) takes pairs of paths relative to the
feature's `config/` directory and `~/.config/`, respectively. Use
`rb.copy_file` for a writable initial copy. Keep the shared sources free of
Nix substitutions.
