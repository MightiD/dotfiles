{
    flake.nixosModules.jellyfin = {
        containerDirs = [
            "/containers/jellyfin/config"
            "/containers/jellyfin/cache"
        ];

        containerNetworks.jellyfin = [ "traefik" ];

        virtualisation.oci-containers.containers.jellyfin = {
            image = "docker.io/jellyfin/jellyfin";
            autoStart = true;

            devices = [
                "/dev/dri/renderD128:/dev/dri/renderD128"
            ];

            volumes = [
                "/containers/jellyfin/config:/config"
                "/containers/jellyfin/cache:/cache"
                "/tank/media:/media"
            ];

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";

                "traefik.enable" = "true";
                "traefik.http.routers.jellyfin.rule" = "Host(`jellyfin.internal`)";
                "traefik.http.routers.jellyfin.entrypoints" = "web";
                "traefik.http.services.jellyfin.loadbalancer.server.port" = "8096";
            };
        };
    };
}
