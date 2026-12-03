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
      nixosModules = modulesOf "nixosModules";
      finixModules = modulesOf "finixModules";
      hjemModules = modulesOf "hjemModules";
      inherit (features) configPaths;
      localPackages = import ./lib/packages.nix {
        inherit lib inputs;
        inherit (features) packages;
      };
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
            hjemModules
            ;
        };
        overlays.default = localPackages.overlay;
      };

      perSystem =
        { system, ... }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [
              localPackages.overlay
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
            };
        };
    };
}
