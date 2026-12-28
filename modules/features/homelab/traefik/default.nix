{
    flake.nixosModules.traefik = {

        podmanNetworks = [ "traefik" ];
        containerNetworks.traefik = [ "traefik" ];

        virtualisation.oci-containers.containers.traefik = {
            image = "docker.io/traefik";
            ports = [ "80:80"];
            autoStart = true;

            volumes = [
                "/run/podman/podman.sock:/var/run/docker.sock:ro"
            ];

            cmd = [
                "--entrypoints.web.address=:80"
                "--providers.docker=true"
                "--providers.docker.exposedbydefault=false"
                "--providers.docker.network=traefik"
                "--api.dashboard=true"
                "--api.insecure=true"
                "--log.level=DEBUG"
                "--accesslog=true"
            ];

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";
                "traefik.enable" = "true";
                "traefik.http.routers.dashboard.rule" = "Host(`dash.internal`)";
                "traefik.http.routers.dashboard.entrypoints" = "web";
            };
        };
    };
}
