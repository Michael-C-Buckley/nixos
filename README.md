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

The flake exports reusable Hjem modules as paths under `hjemModules`, and
`hjemModules.default` imports all feature and preset Hjem modules. The NixOS
adapter in `features/hjem` provides the activation hook.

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
[features/README.md](features/README.md) has the file conventions.

- `features/`: one directory per app or system component, holding its NixOS
  and Hjem modules, its package, and its raw config files
- `presets/`: compositions of features, laid out the same way
- `users/`: per-user modules, laid out the same way
- `hosts/`: one directory per machine, with `nixos.nix` as its entry point.
  Hosts turn on shared presets and features through
  [options](features/README.md#options). Lamina loads shared features from
  `features/<name>/feature.nix`. Each host imports its own hardware and services.
- `lib/`: the loader that turns these directories into flake outputs, and the
  package overlay
