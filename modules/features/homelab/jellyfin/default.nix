{
    flake.nixosModules.jellyfin = {
        containerDirs = [
            "/containers/jellyfin/config"
            "/containers/jellyfin/cache"
        ];

        containerNetworks.jellyfin = [ "traefik" ];

        virtualisation.oci-containers.containers.jellyfin = {
            image = "jellyfin/jellyfin";
            autoStart = true;
            user = "1000:1000";

            devices = [
                "/dev/dri/renderD128:/dev/dri/renderD128"
            ];

            volumes = [
                "/containers/jellyfin/config:/config"
                "/containers/jellyfin/cache:/cache"
                # "/tank/media:/media"
            ];

            extraOptions = [
                "--group-add=303"
                "--group-add=26"
            ];

            networks = [ "traefik" ];

            labels = {
                "traefik.enable" = "true";
                "traefik.http.routers.jellyfin.rule" = "Host(`jellyfin.internal`)";
                "traefik.http.routers.jellyfin.entrypoints" = "web";
                "traefik.http.services.jellyfin.loadbalancer.server.port" = "8096";
            };
        };
    };
}
