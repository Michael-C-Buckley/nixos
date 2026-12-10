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
      featureFiles = builtins.attrValues features.featureFiles;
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
      legacyHostModule = {
        imports = allOf "nixosModules" [
          features.legacy
          presets
          users
        ];
        hjem.extraModules = allOf "hjemModules" [
          features.legacy
          presets
        ];
      };
      nixosModules = modulesOf "nixosModules" // {
        default = {
          _file = "${toString ./flake.nix}#nixosModules.default";
          imports = [ legacyHostModule ] ++ map (file: (import file).config or { }) featureFiles;
        };
      };
      inherit (features) configPaths;
      localPackages = import ./lib/packages.nix {
        inherit lib inputs featureFiles;
        inherit (features.legacy) packages;
      };
      packageOverlay = lib.composeManyExtensions [
        localPackages.overlay
        (import ./features/tpm2/_overlay.nix)
      ];
      # Share one overlaid package set per system across hosts, packages and shells.
      legacyPackages = lib.genAttrs systems (
        system:
        import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ packageOverlay ];
        }
      );
    in
    {
      # Exposed so it is available for any downstreams that use this flake as an input
      lib.tackInputs = inputs;
      inherit
        configPaths
        hjemModules
        nixosModules
        legacyPackages
        ;
      nixosConfigurations = import ./hosts {
        inherit
          self
          inputs
          legacyHostModule
          featureFiles
          ;
      };
      overlays.default = packageOverlay;

      devShells = builtins.mapAttrs (_: pkgs: {
        default = import ./shell.nix { inherit pkgs; };
      }) legacyPackages;
      packages = builtins.mapAttrs (
        _: pkgs:
        localPackages.forPkgs pkgs
        // lib.optionalAttrs (lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.age-1_3_2) {
          inherit (pkgs) age-1_3_2 age-plugin-tpm;
        }
      ) legacyPackages;
    };
}
