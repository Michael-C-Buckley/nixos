{
  description = "Michael's Personal Flake";

  outputs =
    { self, ... }@args:
    let
      inherit (inputs.nixpkgs) lib;
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      systems = args.systemOverrides or (import ./systems.nix);
      loadThings = import ./lib/loadThings.nix { inherit lib; };
      features = loadThings ./features;
      presets = loadThings ./presets;
      users = loadThings ./users;
      # Features at the top level, presets and users in their own namespaces
      modulesOf =
        kind:
        features.${kind}
        // {
          presets = presets.${kind};
          users = users.${kind};
        };
      allOf = kind: lib.concatMap (things: builtins.attrValues things.${kind});
      # `default` imports every module of its kind. Each one does nothing until
      # its option is set, so hosts set options instead of importing paths.
      # Users' Hjem modules say whose home it is, so each user's system module
      # imports its own instead.
      hjemModules = modulesOf "hjemModules" // {
        default = {
          _file = "${toString ./flake.nix}#hjemModules.default";
          imports = allOf "hjemModules" [
            features
            presets
          ];
        };
      };
      systemDefault = kind: {
        _file = "${toString ./flake.nix}#${kind}.default";
        imports = allOf kind [
          features
          presets
          users
        ];
        hjem.extraModules = [ hjemModules.default ];
      };
      nixosModules = modulesOf "nixosModules" // {
        default = systemDefault "nixosModules";
      };
      finixModules = modulesOf "finixModules" // {
        default = systemDefault "finixModules";
      };
      inherit (features) configPaths;
      localPackages = import ./lib/packages.nix {
        inherit lib inputs;
        inherit (features) packages;
      };
      packageOverlay = lib.composeManyExtensions [
        localPackages.overlay
        (final: _: {
          rex-attach = final.localRexAttach;
        })
      ];
    in
    inputs.adios-flake.lib.mkFlake {
      inherit self inputs systems;

      flake = {
        # Exposed so it is available for any downstreams that use this flake as an input
        lib.tackInputs = inputs;
        inherit
          configPaths
          hjemModules
          nixosModules
          finixModules
          ;
        nixosConfigurations = import ./hosts {
          inherit
            self
            inputs
            nixosModules
            finixModules
            ;
        };
        overlays.default = packageOverlay;
      };

      perSystem =
        { system, ... }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [
              packageOverlay
              inputs.hermes.overlays.default
            ];
          };
        in
        {
          # This instance is reused everywhere so that no other nixpkgs has to be imported or reimported
          legacyPackages = pkgs;
          devShells.default = import ./shell.nix { inherit pkgs; };
          packages =
            localPackages.forPkgs pkgs
            // lib.optionalAttrs (system == "x86_64-linux") {
              finix-vm = self.nixosConfigurations.finix-vm.config.system.build.vm;
            }
            // {
              tack = inputs.tack.packages.${system}.tack;
            };
        };
    };
}
