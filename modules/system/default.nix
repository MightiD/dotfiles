{self, ...}: {
    flake.nixosModules.system = {...}: let
        modules = with self.nixosModules; [
            common
            nixSettings
            swap
            user
            networking
            locale
            bootloader
            zsh
            syncthing
            time
            openssh
            sops
            containers
        ];
    in {
        system.stateVersion = "26.05";

        imports = [
            /etc/nixos/hardware-configuration.nix
        ] ++ modules;
    };
}
