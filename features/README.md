# Features

Each directory here is one thing: an app, a shell, or a system component. Its
Nix modules, its package, and its raw config files all live together, so a
module refers to its own files with a short relative path.

## File conventions

| File | Exported as |
| --------------------- | ------------------------------------------------------------- |
| `nixos.nix` | `nixosModules.<name>` |
| `finix.nix` | `finixModules.<name>` |
| `system.nix` | both of the above, when the OS-specific file is absent |
| `hjem.nix` | `hjemModules.<name>` |
| `package.nix` | `packages.<name>`, and `pkgs.local<Name>` through the overlay |
| `<kind>-<variant>.nix` | `<name>-<variant>`, e.g. `yubikey/hjem-linux.nix` |
| `config/` | `configPaths.<name>` |
| `_*.nix` | nothing: private to the directory |

`lib/loadThings.nix` builds these attributes. `presets/` and `users/` follow the
same conventions and are exported under `presets.<name>` and `users.<name>`,
e.g. `hjemModules.presets.desktop`.

A `nixos.nix` or `finix.nix` that should include its sibling `system.nix`
imports it explicitly. Packages are called with the final package set plus
`inputs`, so one package can take another, such as `localGit`.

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
