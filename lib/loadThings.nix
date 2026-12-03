# Collect a directory of things into the attrsets this flake exports.
#
# Each <thing>/ directory may hold:
#   nixos.nix   → nixosModules.<thing>
#   finix.nix   → finixModules.<thing>
#   system.nix  → nixosModules/finixModules.<thing> when the OS-specific file is absent
#   hjem.nix    → hjemModules.<thing>
#   package.nix → packages.<thing>
#   config/     → configPaths.<thing>, raw dotfiles without Nix
# A file named <kind>-<variant>.nix is exported as <thing>-<variant>, e.g.
# yubikey/hjem-linux.nix → hjemModules.yubikey-linux. Names starting with _ are
# private to their directory and never exported.
{ lib }:
root:
let
  kinds = [
    "nixos"
    "finix"
    "system"
    "hjem"
    "package"
  ];
  pattern = "(${lib.concatStringsSep "|" kinds})(-[a-z0-9-]+)?\\.nix";

  things =
    builtins.readDir root
    |> lib.filterAttrs (name: type: type == "directory" && !lib.hasPrefix "_" name);

  # Every exported file as { kind, name, path }
  entries =
    things
    |> lib.mapAttrsToList (
      thing: _:
      builtins.readDir (root + "/${thing}")
      |> lib.filterAttrs (file: type: type == "regular" && builtins.match pattern file != null)
      |> lib.mapAttrsToList (
        file: _:
        let
          match = builtins.match pattern file;
          variant = builtins.elemAt match 1;
        in
        {
          kind = builtins.head match;
          name = thing + lib.optionalString (variant != null) variant;
          path = root + "/${thing}/${file}";
        }
      )
    )
    |> lib.concatLists;

  collect =
    kind:
    entries
    |> lib.filter (entry: entry.kind == kind)
    |> map (entry: lib.nameValuePair entry.name entry.path)
    |> lib.listToAttrs;
in
{
  nixosModules = collect "system" // collect "nixos";
  finixModules = collect "system" // collect "finix";
  hjemModules = collect "hjem";
  packages = collect "package";
  configPaths =
    things
    |> lib.filterAttrs (thing: _: builtins.pathExists (root + "/${thing}/config"))
    |> lib.mapAttrs (thing: _: root + "/${thing}/config");
}
