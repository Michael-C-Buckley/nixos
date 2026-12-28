{
  tags = [ "base" ];
  packages = { callPackage, ... }: {
    git = callPackage ./package.nix { };
    git-credential-sops = callPackage ./package-credential-sops.nix { };
    git-ssh-deploy = callPackage ./package-ssh-deploy.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome {
      imports = [ ./hjem.nix ];
      programs.git.deployKeys.enable = true;
    };
  };
}
