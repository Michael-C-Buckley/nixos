# Rootbeer on Debian

The `base` profile manages my CLI environment on non-NixOS Linux. It needs no
Nix installation. NixOS and macOS stop before declaring any operations.
The login shell and SSH agent stay under the host's control. The optional
[`linux_desktop` profile](#linux-desktop) adds Wayland configuration.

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

Zsh loads the Rootbeer environment, shared aliases and a
[native prompt](../modules/README.md#zsh-prompt). In Zsh,
run `zsh-plugins-install` and start a new shell to enable abbreviations
and the other [Zsh plugins](../modules/shells/zsh/config/zshrc).

The base profile also links the [Bash config](../modules/shells/bash/README.md).
To use it with Debian's Bash, add `source ~/.config/bash/bashrc` at the end
of `~/.bashrc`.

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

## Linux desktop

The [desktop preset](../modules/presets/desktop/rootbeer.lua) includes `base`
and configures both Umbriel and Hyprland. Select the session at login.
The distribution provides the compositors, session entries, desktop portals,
Noctalia and Kitty. You can install just the compositor you use. The configs
were checked with Umbriel 1.1, Lua-based Hyprland 0.57 and Noctalia 5.

From the checkout, preview the desktop profile and save the selection locally.

```sh
rb apply --dry-run --profile linux_desktop
printf '%s\n' linux_desktop > .profile
rb apply --locked
```

Back up existing configs before applying. Rootbeer generates
`~/.config/noctalia/config.toml` and `~/.config/umbriel/config.toml` from
the shared TOML. Move old files or links aside if they lack the generated
header. Changes to generated files can be replaced on the next apply.
Selecting `base` again leaves previously installed desktop files in place.

Each compositor starts Noctalia, so avoid enabling a second copy as a user
service. Hyprland uses `dbus-update-activation-environment`, Bash, `flock`
and `socat` for session startup. Both sessions use Super+Return for Kitty,
Super+Space for the launcher, Super+B for Debian's `x-www-browser` and
Super+E for `xdg-open .`. Media keys use `wpctl` and `playerctl`.
Hyprland's Super+Ctrl+Shift+S shortcut uses `slurp`, `grim`, `wl-copy`
and `notify-send` and temporarily lifts capture redaction. The extra
Helium shortcuts require the corresponding launchers.

### Local displays

Both compositors use automatic display selection by default. For Umbriel,
put output tables in `~/.config/umbriel/outputs.toml` and rerun `rb apply --locked`.

```toml
[output.eDP-1]
mode = "1920x1080@60"
workspaces = 10
```

Hyprland loads `~/.config/hypr/monitors.lua` after the shared fallback rule
when present. Replace the output name and mode with your own.

```lua
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
```

## Adding features

[init.lua](../init.lua) checks `--profile`, then a Git-ignored `.profile` in the
checkout, then defaults to `base`. Both profiles share the same package lock.
For extra tools on one machine use, for example, `rb use kubectl yq`.
Rootbeer reconciles the lock with the selected packages, so changing that
set between profiles would also change the tracked lock.

Add a feature's `rootbeer.lua` to the appropriate preset
with `require("modules/<group>/<feature>/rootbeer")`. The
[link helper](../lib/rootbeer.lua) takes pairs of paths relative to the
feature's `config/` directory and `~/.config/`, respectively. Use
`rb.copy_file` for a writable initial copy. Keep the shared sources free of
Nix substitutions.
