{ lib, modulesDir }:
let
  inherit (lib.fileset) toList fileFilter;
  findModule = name: toList (fileFilter (f: f.name == "${name}.nix") modulesDir);
  getModules =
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
{
  nixosFiles = getModules "nixos";
  packageFiles = getModules "packages";
  hjemModules = getModules "hjem";
  homeModules = getModules "home";
  configPaths = findConfigs modulesDir;
}
