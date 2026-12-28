# Features

Each feature directory holds its Nix modules, packages, and raw config files
together, so a module refers to its own files with a short relative path.
Features can be grouped in subdirectories at any depth, including `presets/`
and `users/`.

## File conventions

| File | Exported as |
| --------------------- | ------------------------------------------------------------- |
| `nixos.nix` | Lamina entry point for `nixosModules.<name>` |
| `hjem.nix` | `hjemModules.<name>` |
| `home.nix` | `homeModules.<name>` for standalone Home Manager |
| `rootbeer.lua` | Optional Linux home feature loaded by a Rootbeer preset |
| `packages.nix` | Lamina package declarations for a directory without NixOS configuration |
| `package.nix` | Package recipe called by `nixos.nix` or `packages.nix` |
| `config/` | `configPaths.<name>` |

`lib/findModules.nix` discovers these entries recursively. Each module export uses
the name of its immediate parent directory, so `presets/desktop/hjem.nix`
is `hjemModules.desktop` and `users/michael/nixos.nix` is `nixosModules.michael`.
Use distinct directory names for entries of the same kind.

Rootbeer uses explicit Lua imports. The [base preset](presets/base/rootbeer.lua)
selects features and general CLI tools. The optional
[desktop preset](presets/desktop/rootbeer.lua) configures host-installed
graphical applications using the same package lock. See the
[Rootbeer setup](../docs/rootbeer.md) for the deployment conventions.

In `nixos.nix`, `tags` selects host roles, `config` contains the NixOS module,
and `packages` declares any companion packages. Where `config` also registers
a Hjem module, `nixosModule` exposes the system module for direct imports and
the named flake export. Set `_file` and `key` inside that system module to
`__curPos.file` so Nix keeps source locations and deduplicates direct imports
and Lamina selections. Each declared package is available under its declared
name in the flake and through `pkgs.local<Name>` in the overlay. Raw configs
can live in a feature directory with just a `config/` subdirectory.

A `nixos.nix` that uses its sibling `system.nix` imports it explicitly.
Use `hjemModules.<name>` or `homeModules.<name>` to import another feature's
home module and `configPaths.<name>` for its raw files. The package scope
supplies `inputs`, `configPaths`, and `flakeShell` alongside the final package
set, so one package can take another, such as `localGit`.

## Options

`hosts/default.nix` assigns the `base`, `metal`, `desktop`, `server` and
`libvirt-machine` roles. Lamina loads a tagged feature or NixOS preset on
hosts with any of its tags. Features like `cursor`, `network-tools` and
`fonts` apply their NixOS settings when imported.
Feature modules that configure an upstream service can set its enable
option with `mkDefault` and let the host override it.

When importing `nixosModules.default` into another NixOS configuration,
pass roles through `specialArgs.tags` to select tagged modules. For a desktop
on bare metal, pass `[ "base" "metal" "desktop" ]`. Named
exports such as `nixosModules.cursor` import the feature directly.

`homeModules.base` imports the Home Manager features for non-NixOS Linux.
Combine it with `homeModules.michael` for the user defaults. When building
a separate home, pass `extraSpecialArgs = { inherit (personal) homeModules; };`
and use `personal.legacyPackages.<system>` for `pkgs`. See the
[standalone home](../README.md#home-manager) for how to extend it.

`hjemModules.default` supplies the shared Hjem, SSH agent, Hyprland and
Noctalia modules. Lamina selects personal features through the host's
tags in `hosts/default.nix`. A feature can attach its Hjem module to
Michael's home when his user is enabled.

```nix
# modules/cli/lazygit/nixos.nix
{
  tags = [ "lazygit" ];
  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
```

- `base` selects CLI packages, Git with deploy keys, direnv, Nix, Neovim,
  [Bash](shells/bash/README.md), Nushell and Starship.
- `desktop` selects the managed desktop preset, Neovim, Gram, Helix, Rio,
  Wayland tools and YubiKey support. The preset imports the Umbriel and
  Noctalia home configs even when their NixOS modules are masked.
- `dev`, `fish`, `zsh`, `kitty`, `lazygit` and `tpm2` opt into the
  corresponding home modules.
  `generic-graphics` requires a home with `environment.genericLinux` enabled.

Use `programs.umbriel.settings`, `programs.rio.package`,
`programs.rio.extraConfig` and `programs.git.deployKeys.enable` inside the
home for application settings. Other users can import individual modules
from `hjemModules` directly.

Upstream modules such as sops-nix and Lanzaboote load whenever Lamina selects
their feature. Hjem consumers on nix-darwin need declarations for gated
`systemd` options before importing `hjemModules.default`.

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

## Zsh prompt

The [native Zsh prompt](shells/zsh/config/prompt.zsh) follows the two-line
layout of the [Fish prompt](shells/fish/config/starship_prompt.fish).
It works before plugins are installed. The prompt collapses to a gray
`❯` when you accept a command.

Git discovery and status run in the background. In a repository, Git
refreshes every five seconds while you edit. Set `prompt_refresh_interval=0`
to refresh only on new prompts, or set it to a positive number of seconds.
The markers show changes (`*`), conflicts (`*;`), commits ahead or behind
(`⇡` and `⇣`) and stashes (`≡`).

## Fish with or without Nix

The `fish` package loads `fish/config/config.fish` and supplies the prompt switcher
and fzf widgets. With a system-installed Fish, you can source the shared file
from your own `config.fish`. Set `SHELL_COMMON_DIR` to the checkout's
`modules/shell/config` directory to load its aliases and abbreviations.

Set overrides in the login environment or in a local Fish `conf.d` file, which
runs before the shared startup. This example uses checkouts under `~/src`.

```fish
set -gx NH_FLAKE "$HOME/src/flake"
set -gx SHELL_COMMON_DIR "$HOME/src/new-flake/modules/shell/config"
```

On macOS, Fish uses the OpenPGP card agent at `~/.ssh/agent/openpgp.sock`.
On Linux, Fish inherits the session's `SSH_AUTH_SOCK`. If that socket is
unavailable, Fish tries `~/.ssh/agent/custom.sock`, then
`$XDG_RUNTIME_DIR/ssh-agent.sock`, then `~/.ssh/agent/internal.sock`. For that
lookup, `XDG_RUNTIME_DIR` defaults to `/run/user/<uid>`.
Set `XDG_CONFIG_HOME` before starting Fish to select a different startup
directory. The shared config applies XDG defaults to empty or unset values.

## GPG

Enable `programs.gnupg.agent.enable` on NixOS for the `gpg` command and a
per-user agent. For terminal passphrase prompts, set `GPG_TTY` to the output
of `tty` in the interactive shell.

The `desktop` tag enables YubiKey support. Run `gpg --card-status` to check
the card.
