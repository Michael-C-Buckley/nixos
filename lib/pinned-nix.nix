{ lib }:
inputs:
let
  # Tack also exposes a __functor; only register actual flake inputs.
  # Keep the standalone Home Manager input out of the NixOS and Hjem registries.
  flakes = lib.filterAttrs (
    name: input: name != "home-manager" && builtins.isAttrs input && input._type or null == "flake"
  ) inputs;
in
{
  registry = lib.mapAttrs (_: input: {
    to = {
      type = "path";
      path = input.outPath;
    };
  }) flakes;
  nixPath = lib.mapAttrsToList (name: input: "${name}=${input.outPath}") flakes;
}
