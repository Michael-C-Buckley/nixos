# My Nix & NixOS Flake

This is the 7th generation of rewrite on my flake since I've come to nixos.

Significant amounts of things have changed over time.
I've changed onto and off-of of some patterns, designs, and techniques that have led
to various places and taught me so much.
Invariably, I'll continue that trend as each iteration lets me experiments.

## Major Frameworks

### [Lamina](https://github.com/iynaix/lamina)

This is a project about the composing output from modules that drew some inspiration from
Flake-Parts and Dendritic patterns without the extra bulk or boilerplate.

I'm using it as intended to compose just tags for hosts.

### Native Wrappers

I do use `pkgs.symlinkJoin` on occasion for wrapping my own packages.
It is mainly for ergonomics and not some desire to purge things from my
systems, like home files.

### Hjem

NixOS homes use Hjem. [Lamina tags](modules/README.md#options) select the
features for Michael's home. The flake exports individual Hjem modules under
`hjemModules`. The NixOS adapter in `modules/system/hjem` provides the activation hook.
Standalone Hjem homes are deprecated.

### Home Manager

Debian and AerynOS share `homeConfigurations.michael` on x86-64 Linux.
The [base preset](modules/presets/base/home.nix) supplies the CLI packages,
Neovim, [Bash](modules/shells/bash/README.md), [Zsh](modules/README.md#zsh-prompt),
Git and direnv. The host keeps its login shell
and graphics drivers. Git reads the shared defaults and then
`~/.config/git/local.inc` for local identity, signing and credentials.

From this checkout, use Nix with `nix-command`, `flakes` and `pipe-operators`
enabled. Build first and inspect the files before activating.

```sh
generation=$(nix build --no-link --print-out-paths .#homeConfigurations.michael.activationPackage)
find -H "$generation/home-files" -type l
```

Back up conflicting dotfiles and retire any Hjem or Rootbeer links to the
same files. Then run `"$generation/activate"` and start a new Zsh session.
For subsequent updates, run `home-manager switch --flake .#michael`.
`nh home` defaults to the checkout at `~/.config/nixos`.

A private flake can extend the public home with its own modules. With
this flake as the `personal` input, use the following in its outputs.

```nix
homeConfigurations.michael = personal.homeConfigurations.michael.extendModules {
  modules = [
    ./work.nix
    { programs.nh.homeFlake = "/home/michael/.config/work"; }
  ];
};
```

### Rootbeer

On non-NixOS Linux machines without Nix, [Rootbeer](docs/rootbeer.md)
installs my CLI tools and links the same raw configs from this checkout.
The optional [Linux desktop profile](docs/rootbeer.md#linux-desktop)
configures Umbriel, Hyprland, Noctalia and Kitty.
The [Lua entry point](init.lua) runs independently of the flake.

### Portability

This is an implicit one, though I want my computing experience to be durable as I progress.
That was the appeal to come to NixOS in the first place.
However, nix and nixos are not prisons for my systems and configurations.
As such, certain aspects will have more "raw" implementations.

These include:

- Providing my own modules and solutions
- Keeping dotfiles in pure text format with minimal interpolation

I'm buffered against upstream changes for important things, as well as the ability
to take these dots and use them anywhere.

## Layout

Everything is grouped by the thing it configures rather than by module type.
[modules/README.md](modules/README.md) has the file conventions.

- `modules/`: directories for apps and system components, holding their NixOS,
  Hjem and Home Manager modules, packages, and raw config files
- `modules/presets/`: compositions of features
- `modules/users/`: per-user modules
- `hosts/`: one directory per machine, with `nixos.nix` as its entry point.
  Lamina selects shared features and NixOS presets by
  [host role](modules/README.md#options). Each host imports its own hardware
  and services.
- `lib/`: the loader that turns these directories into flake outputs, and the
  package overlay
