{
  description = "Michael's Personal Flake";

  outputs =
    { self, ... }@args:
    let
      inherit (inputs.nixpkgs) lib;
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      systems = args.systemOverrides or (import ./systems.nix);

      features = import ./lib/findFeatures.nix { inherit lib; };
      inherit (features) configPaths;
      featureFiles = builtins.attrValues features.featureFiles;

      hjemModules = features.hjemModules // {
        default = {
          _file = "${toString ./flake.nix}#hjemModules.default";
          # Personal home modules are imported by their user's NixOS module.
          imports = lib.filter (path: !lib.path.hasPrefix ./features/users path) (
            builtins.attrValues features.hjemModules
          );
        };
      };

      hjemDefaults = {
        hjem.extraModules = [ hjemModules.default ];
      };

      nixosModules = features.nixosModules // {
        default = args: {
          _file = "${toString ./flake.nix}#nixosModules.default";
          imports = [
            hjemDefaults
          ]
          ++ inputs.lamina.lib.mkHost (args.host or "") {
            tags = args.tags or [ ];
            system = args.system or "x86_64-linux";
            modules = featureFiles;
            nixosSystem = { modules, ... }: modules;
          };
        };
      };

      localPackages = import ./lib/packages.nix {
        inherit lib inputs featureFiles;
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
          hjemDefaults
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
