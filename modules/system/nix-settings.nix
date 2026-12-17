{inputs, ...}: {
    perSystem = {system, ...}: {
        _module.args = {
            unstablePkgs = import inputs.nixpkgs-unstable {
                inherit system;
            };
        };
    };
    flake.nixosModules.nixSettings = {
        nix.gc = {
            automatic = true;
            dates = "weekly";
            options = "--delete-older-than 7d";
        };
        nix.optimise.automatic = true;

        virtualisation.vmVariant = {
            virtualisation = {
                memorySize = 8192;
                cores = 4;
            };
        };
    };
}
