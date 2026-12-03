{
  config,
  lib,
  modules,
  ...
}:
{
  imports = [ modules.limine ];

  config = lib.mkIf config.programs.limine.enable {
    programs.limine = {
      efiSupport = true;
      biosSupport = false;
      maxGenerations = lib.mkDefault 15;
    };
  };
}
