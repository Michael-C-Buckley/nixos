# Features

Each directory here is one thing: an app, a shell, or a system component. Its
Nix modules, its package, and its raw config files all live together, so a
module refers to its own files with a short relative path.

## File conventions

| File | Exported as |
| --------------------- | ------------------------------------------------------------- |
| `nixos.nix` | `nixosModules.<name>` |
| `system.nix` | `nixosModules.<name>` when `nixos.nix` is absent |
| `hjem.nix` | `hjemModules.<name>` |
| `package.nix` | `packages.<name>`, and `pkgs.local<Name>` through the overlay |
| `<kind>-<variant>.nix` | `<name>-<variant>`, e.g. `yubikey/hjem-linux.nix` |
| `config/` | `configPaths.<name>` |
| `_*.nix` | nothing: private to the directory |

`lib/loadThings.nix` builds these attributes. `presets/` and `users/` follow the
same conventions and are exported under `presets.<name>` and `users.<name>`,
e.g. `hjemModules.presets.desktop`.

A `nixos.nix` that uses its sibling `system.nix` imports it explicitly.
Packages are called with the final package set plus `inputs`, so one package
can take another, such as `localGit`.

## Options

`nixosModules.default` imports every feature, preset and user module, and adds
`hjemModules.default` to every Hjem home. That module imports every feature
and preset Hjem module. Hosts get these through `hosts/default.nix`.
A module does nothing until its gate is on, so hosts and presets set options
instead of importing paths.

A module gates on the upstream option it builds on, when that option is off by
default: libvirt on `virtualisation.libvirtd.enable`, btrfs on
`boot.supportedFilesystems.btrfs`, which NixOS sets from `fileSystems`.
Otherwise it declares `custom.<name>.enable`, named after its directory. That
includes upstream toggles that are on by default, such as `nix.enable`,
`security.sudo.enable` and `xdg.mime.enable`, since they can't say whether a host
wants these settings. A module that declares a program's interface itself, such
as Hjem's `programs.hyprland`, gates on that interface's own `enable`.

Presets are `custom.presets.<name>.enable`. They turn on their features with
`mkDefault`, so a host can turn one back off:

```nix
custom.presets.desktop.enable = true;
custom.oxwc.enable = false;
```

Each user module declares `custom.users.<name>.enable`, imports its own
`hjem.nix` into its home, and joins the groups of the features that are on.
Features never name users.

`imports` can't sit behind a gate, so a module that imports an upstream module,
such as sops-nix or Lanzaboote, imports it on every host. Hjem consumers on
nix-darwin need declarations for gated `systemd` options before importing
`hjemModules.default`.

## Raw configs

`config/` holds plain dotfiles with minimal interpolation. Nix is not the only
consumer I intend to support, so these stay usable without it.

In Nix, refer to a single file where you can, so that only that file is copied
to the store:

```nix
# Inside the feature
./config/zshrc

# From outside the flake
configPaths.zsh + "/zshrc"
```

Interpolating a directory, as in `"${configPaths.zsh}/zshrc"`, copies all of
it.

## Fish with or without Nix

The `fish` package loads `fish/config/config.fish` and supplies the prompt switcher
and fzf widgets. With a system-installed Fish, you can source the shared file
from your own `config.fish`. Set `SHELL_COMMON_DIR` to the checkout's
`features/shell/config` directory to load its aliases and abbreviations.

Set overrides in the login environment or in a local Fish `conf.d` file, which
runs before the shared startup. This example uses checkouts under `~/src`.

```fish
set -gx NH_FLAKE "$HOME/src/flake"
set -gx SHELL_COMMON_DIR "$HOME/src/new-flake/features/shell/config"
```

Fish inherits the session's `SSH_AUTH_SOCK`. On Linux, if that socket is
unavailable, Fish tries `~/.ssh/agent/custom.sock`, then
`$XDG_RUNTIME_DIR/ssh-agent.sock`, then `~/.ssh/agent/internal.sock`. For that
lookup, `XDG_RUNTIME_DIR` defaults to `/run/user/<uid>`.
Set `XDG_CONFIG_HOME` before starting Fish to select a different startup
directory. The shared config applies XDG defaults to empty or unset values.

## GPG

Enable `programs.gnupg.agent.enable` on NixOS for the `gpg` command and a
per-user agent. For terminal passphrase prompts, set `GPG_TTY` to the output
of `tty` in the interactive shell.

For a YubiKey with its OpenPGP application enabled, also set
`custom.yubikey.enable = true;` on the host. The desktop presets already
enable that option. Run `gpg --card-status` to check the card.
