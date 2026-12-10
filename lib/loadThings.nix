# Collect a directory of things into the attrsets this flake exports.
#
# Each <thing>/ directory may hold:
#   feature.nix → Lamina entry point for host composition and packages
#   nixos.nix   → nixosModules.<thing>
#   system.nix  → nixosModules.<thing> when nixos.nix is absent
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
    "system"
    "hjem"
    "package"
  ];
  pattern = "(${lib.concatStringsSep "|" kinds})(-[a-z0-9-]+)?\\.nix";

  things =
    builtins.readDir root
    |> lib.filterAttrs (name: type: type == "directory" && !lib.hasPrefix "_" name)
    |> lib.mapAttrs (name: _: builtins.readDir (root + "/${name}"));
  featureFiles =
    things
    |> lib.filterAttrs (_: files: files."feature.nix" or null == "regular")
    |> lib.mapAttrs (name: _: root + "/${name}/feature.nix");

  # Every exported file as { kind, name, path }
  entries =
    things
    |> lib.mapAttrsToList (
      thing: files:
      files
      |> lib.filterAttrs (file: type: type == "regular" && builtins.match pattern file != null)
      |> lib.mapAttrsToList (
        file: _:
        let
          match = builtins.match pattern file;
          variant = builtins.elemAt match 1;
        in
        {
          inherit thing;
          kind = builtins.head match;
          name = thing + lib.optionalString (variant != null) variant;
          path = root + "/${thing}/${file}";
        }
      )
    )
    |> lib.concatLists;

  collect =
    files: kind:
    files
    |> lib.filter (entry: entry.kind == kind)
    |> map (entry: lib.nameValuePair entry.name entry.path)
    |> lib.listToAttrs;

  index = files: {
    nixosModules = collect files "system" // collect files "nixos";
    hjemModules = collect files "hjem";
    packages = collect files "package";
  };
in
index entries
// {
  inherit featureFiles;
  legacy = index (lib.filter (entry: !(featureFiles ? ${entry.thing})) entries);
  configPaths =
    things
    |> lib.filterAttrs (thing: _: builtins.pathExists (root + "/${thing}/config"))
    |> lib.mapAttrs (thing: _: root + "/${thing}/config");
}
