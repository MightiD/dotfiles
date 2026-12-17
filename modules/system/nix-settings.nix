{
    flake.nixosModules.nixSettings = {
        nix.settings.experimental-features = ["nix-command" "flakes"];
        nixpkgs.config.allowUnfree = true;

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
