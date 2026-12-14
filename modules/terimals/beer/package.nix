# Simple passthru derivation will catch the same overrides that my tack uses
# and exposes it to the flake level as an output
{ inputs, stdenv }:
inputs.beer.packages.${stdenv.hostPlatform.system}.beer or null
