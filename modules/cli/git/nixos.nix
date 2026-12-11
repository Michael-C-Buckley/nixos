{
  packages = { callPackage, ... }: {
    git = callPackage ./package.nix { };
    git-credential-sops = callPackage ./package-credential-sops.nix { };
    git-ssh-deploy = callPackage ./package-ssh-deploy.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
