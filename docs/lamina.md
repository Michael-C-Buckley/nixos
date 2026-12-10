# Lamina

This framework allows me to have the upsides of something like a dendritic pattern but without the boilerplate.
It is used for discovery and automatic import of matching modules.
The hosts and tags keys within a lamina module is how this is accomplished.

## My Architecture

I split out most of my individual components by features.
Each `feature/<NAME>` has a standard layout which may consist of files for:

- `feature.nix`

The base lamina module where tags and imports of the other local modules are defined.

- `nixos.nix`

A standard nixos compatible module which works without any external dependencies.
All external framework segments are held in other modules.
Exceptions to external imports as part of my systems like Hjem or Sops-nix, etc.

- `hjem.nix`

Modules that are additional hjem modules, do not require external frameworks.

- `darwin.nix`

Similar pattern as above but for nix-darwin.

- `config/`

Config files for the local feature, used in linking or wrapping.

- `system.nix`

Hold-over from when I had a mixed flake of NixOS and Finix.
These modules are compatible with both architectures.

## Feature Design

I try to keep features as isolated as possible, thus I have the above listed architecture.
Feature modules are discovered, and then that handles much of the importing I need.
The feature itself may have locally referenced paths, such as configs.
This overall design pattern lets me have a mix of arbitrary layout within the flake,
but also a useful locally bounded approach.
