# Feature packages are exposed through the overlay as `pkgs.local<Name>` and
# through the flake under their declared names.
#
# Packages are called from the final package set plus `inputs`, so one can
# depend on another, e.g. claudebox takes `localGit`.
{
  lib,
  inputs,
  packageFiles,
  configPaths,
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
    inputs.lamina.lib.mkPackages pkgs packageFiles {
      inherit inputs;
      callPackage = pkgs.newScope {
        inherit inputs configPaths;
        flakeShell = import ./flake-shell-packages.nix pkgs;
      };
    };
in
{
  overlay =
    final: _prev:
    lib.mapAttrs' (name: package: lib.nameValuePair (localName name) package) (packagesFor final);

  # The overlay's packages that are available on this package set's platform
  forPkgs =
    pkgs:
    lib.mapAttrs (name: _: pkgs.${localName name}) (packagesFor pkgs)
    |> lib.filterAttrs (
      _: package: package != null && lib.meta.availableOn pkgs.stdenv.hostPlatform package
    );
}
