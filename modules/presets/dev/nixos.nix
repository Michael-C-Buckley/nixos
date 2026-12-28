{
  tags = [
    "desktop"
    "dev"
  ];
  config =
    args@{
      lib,
      michaelHome,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      hjem.users = lib.mkIf (lib.elem "dev" (args.tags or [ ])) (michaelHome ./hjem.nix);
      environment.systemPackages = import ./_packages.nix pkgs;
    };
}
