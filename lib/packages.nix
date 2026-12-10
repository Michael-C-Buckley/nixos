# Every features/<name>/package.nix becomes `pkgs.local<Name>` through the
# overlay, and a flake package under its plain name. The `local` prefix keeps
# them distinct from nixpkgs, so they can be more explicitly identified.
#
# Packages are called from the final package set plus `inputs`, so one can
# depend on another, e.g. claudebox takes `localGit`.
{
  lib,
  inputs,
  packages,
  featureFiles,
}:
let
  # `local` and the name in upper camel case: git-credential-sops →
  # localGitCredentialSops
  localName =
    name:
    "local"
    + lib.concatMapStrings (
      part: lib.toUpper (builtins.substring 0 1 part) + builtins.substring 1 (-1) part
    ) (lib.splitString "-" name);

  packagesFor =
    pkgs:
    let
      callPackage = pkgs.newScope { inherit inputs; };
    in
    lib.mapAttrs (_: path: callPackage path { }) packages
    // inputs.lamina.lib.mkPackages pkgs featureFiles { inherit inputs; };
in
{
  overlay =
    final: _prev:
    lib.mapAttrs' (name: package: lib.nameValuePair (localName name) package) (packagesFor final);

  # The overlay's packages that are available on this package set's platform
  forPkgs =
    pkgs:
    lib.mapAttrs (name: _: pkgs.${localName name}) (packagesFor pkgs)
    |> lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform);
}
