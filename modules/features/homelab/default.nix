{inputs, self, ...}: {
    flake.nixosModules.homelabContainers = {
        imports = with self.nixosModules; [
            helperFunctions

            ddns
            traefik
            pihole
            jellyfin
            immich
            gitea
            arr
            tsExits
        ];
    };
}
