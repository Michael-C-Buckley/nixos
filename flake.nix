{
  description = "Michael's Personal Flake";

  outputs =
    { self, ... }@args:
    let
      inherit (inputs.nixpkgs) lib;
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      systems = args.systemOverrides or (import ./systems.nix);

      modules = import ./lib/findModules.nix { inherit lib; };
      inherit (modules) configPaths homeModules;
      nixosFiles = builtins.attrValues modules.nixosFiles;
      packageFiles = nixosFiles ++ builtins.attrValues modules.packageFiles;

      hjemModules = modules.hjemModules // {
        default = {
          _file = "${toString ./flake.nix}#hjemModules.default";
          # Personal home modules are imported by their user's NixOS module.
          imports = lib.filter (path: !lib.path.hasPrefix ./modules/users path) (
            builtins.attrValues modules.hjemModules
          );
        };
      };

      hjemDefaults = {
        hjem.extraModules = [ hjemModules.default ];
      };

      nixosModules =
        lib.mapAttrs (
          _: path:
          let
            entry = import path;
          in
          entry.nixosModule or entry.config
        ) modules.nixosFiles
        // {
          default = args: {
            _file = "${toString ./flake.nix}#nixosModules.default";
            imports = [
              hjemDefaults
            ]
            ++ inputs.lamina.lib.mkHost (args.host or "") {
              tags = args.tags or [ ];
              system = args.system or "x86_64-linux";
              modules = nixosFiles;
              nixosSystem = { modules, ... }: modules;
            };
          };
        };

      localPackages = import ./lib/packages.nix {
        inherit lib inputs packageFiles;
      };

      packageOverlay = lib.composeManyExtensions [
        localPackages.overlay
        # TODO: fix relative pathing
        (import ./modules/security/tpm2/_overlay.nix)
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
        homeModules
        nixosModules
        legacyPackages
        ;

      homeConfigurations.michael = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = legacyPackages.x86_64-linux;
        extraSpecialArgs = { inherit homeModules; };
        modules = [
          homeModules.base
          homeModules.michael
          { nix = import ./lib/pinned-nix.nix { inherit lib; } { inherit (inputs) nixpkgs; }; }
        ];
      };

      nixosConfigurations = import ./hosts {
        inherit
          self
          inputs
          hjemDefaults
          nixosFiles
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
