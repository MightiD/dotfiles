{inputs, self, ...}: {
    flake.nixosModules.homelabContainers = {
        imports = with self.nixosModules; [
            helperFunctions

            traefik
            pihole
            jellyfin
            immich
            arr
        ];
    };
}
