# A tagged feature can contribute to Michael's home without creating the user.
{ config, lib }:
homeModule:
lib.mkIf (config.custom.users.michael.enable or false) {
  michael.imports = [ homeModule ];
}
