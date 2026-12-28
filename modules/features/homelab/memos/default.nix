{
    flake.nixosModules.memos = {
        containerDirs = [
            "/containers/memos"
        ];

        containerNetworks.memos = [ "traefik" ];

        virtualisation.oci-containers.containers.memos = {
            image = "docker.io/neosmemo/memos:stable";
            autoStart = true;

            volumes = [
                "/containers/memos:/var/opt/memos"
            ];

            environment = {
                MEMOS_PORT = "5230";
                MEMOS_DRIVER = "sqlite";
                MEMOS_INSTANCE_URL = "http://memos.internal";
            };

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";

                "traefik.enable" = "true";
                "traefik.http.routers.memos.rule" = "Host(`memos.internal`)";
                "traefik.http.routers.memos.entrypoints" = "web";
                "traefik.http.services.memos.loadbalancer.server.port" = "5230";
            };
        };
    };
}
