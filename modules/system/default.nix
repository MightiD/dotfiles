{self, ...}: {
    flake.nixosModules.system = {...}: let
        modules = with self.nixosModules; [
            common
            nixSettings
            user
            networking
            locale
            bootloader
            zsh
            nh
            syncthing
            time
            openssh
            containers
        ];
    in {
        nix.settings.experimental-features = ["nix-command" "flakes"];
        nixpkgs.config.allowUnfree = true;

        system.stateVersion = "26.05";

        imports = [
            /etc/nixos/hardware-configuration.nix
        ] ++ modules;
    };
}
