{
    flake.nixosModules.portainer = {
        containerDirs = [
            "/containers/portainer"
        ];

        containerNetworks.portainer = [ "traefik" ];

        virtualisation.oci-containers.containers.portainer = {
            image = "docker.io/portainer/portainer-ce:lts";
            autoStart = true;

            volumes = [
                "/containers/portainer:/data"
                "/run/podman/podman.sock:/var/run/docker.sock"
            ];

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";

                "traefik.enable" = "true";
                "traefik.http.routers.portainer.rule" = "Host(`portainer.internal`)";
                "traefik.http.routers.portainer.entrypoints" = "web";
                "traefik.http.services.portainer.loadbalancer.server.port" = "9000";
            };
        };
    };
}
