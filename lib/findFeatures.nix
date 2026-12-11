{ lib }:
let
  inherit (lib.fileset) toList fileFilter;
  # Returns a list of all the NAME modules from the feature folder
  findModule = name: toList (fileFilter (f: f.name == "${name}.nix") ../features);
  getFeature =
    name: lib.listToAttrs (map (p: lib.nameValuePair (baseNameOf (dirOf p)) p) (findModule name));

  # For config folders, it's a little trickier as it needs recursion
  findConfigs =
    dir:
    lib.concatMapAttrs (
      name: type:
      let
        path = dir + "/${name}";
      in
      if type != "directory" then
        { }
      else if name == "config" then
        { ${baseNameOf dir} = path; }
      else
        findConfigs path
    ) (builtins.readDir dir);
in
# Takes the list and gets the parent, which is the name of feature regardless of nesting or depth
{
  featureFiles = getFeature "feature";
  hjemModules = getFeature "hjem";
  nixosModules = getFeature "nixos";
  configPaths = findConfigs ../features;
}
