{self, inputs, ...}: {
    flake.nixosConfigurations.homelab = inputs.nixpkgs.lib.nixosSystem {
        modules = with self.nixosModules; [
            homelabHostConfiguration
            intelDrivers
            system
            zfs
            smart
            networking-homelab
            smbServer
            resticBackup
            homelabContainers
        ];
    };
}
