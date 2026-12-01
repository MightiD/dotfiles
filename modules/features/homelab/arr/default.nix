{
    flake.nixosModules.arr = {
        containerDirs = [
            "/containers/arr"
            "/containers/arr/gluetun"
            "/containers/arr/qbittorrent"
            "/containers/arr/prowlarr"
            "/containers/arr/sonarr"
            "/containers/arr/radarr"
        ];
        podmanNetworks = [ "arr" ];

        containerNetworks = {
            gluetun = [ "arr" "traefik" ];
            sonarr = [ "arr" "traefik" ];
            radarr = [ "arr" "traefik" ];
        };

        virtualisation.oci-containers.containers = {
            gluetun = {
                image = "docker.io/qmcgaw/gluetun:latest";
                autoStart = true;

                environmentFiles = [ /containers/arr/arr.env ];

                environment = {
                    UPDATER_PERIOD = "24h";
                };

                extraOptions = [
                    "--cap-add=NET_ADMIN"
                ];

                devices = [
                    "/dev/net/tun:/dev/net/tun"
                ];

                volumes = [
                    "/containers/arr/gluetun:/gluetun"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "traefik.enable" = "true";
                    "traefik.http.routers.qbt.rule" = "Host(`qbt.internal`)";
                    "traefik.http.routers.qbt.entrypoints" = "web";
                    "traefik.http.services.qbt.loadbalancer.server.port" = "8080";
                    "traefik.http.routers.qbt.service" = "qbt";
                    "traefik.http.routers.prowlarr.rule" = "Host(`prowlarr.internal`)";
                    "traefik.http.routers.prowlarr.entrypoints" = "web";
                    "traefik.http.services.prowlarr.loadbalancer.server.port" = "9696";
                    "traefik.http.routers.prowlarr.service" = "prowlarr";
                };
            };

            qbittorrent = {
                image = "lscr.io/linuxserver/qbittorrent:latest";
                autoStart = true;

                environmentFiles = [ "/containers/arr/arr.env" ];
                environment = {
                    WEBUI_PORT = "8080";
                };

                volumes = [
                    "/containers/arr/qbittorrent:/config"
                    "/tank/media:/media"
                ];

                dependsOn = [ "gluetun" ];

                extraOptions = [
                    "--network=container:gluetun"
                ];
            };

            prowlarr = {
                image = "lscr.io/linuxserver/prowlarr:latest";
                autoStart = true;

                environmentFiles = [ "/containers/arr/arr.env" ];

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/prowlarr:/config"
                ];

                dependsOn = [ "gluetun" ];

                extraOptions = [
                    "--network=container:gluetun"
                ];
            };

            sonarr = {
                image = "lscr.io/linuxserver/sonarr:latest";
                autoStart = true;

                environmentFiles = [ "/containers/arr/arr.env" ];

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/sonarr:/config"
                    "/tank/media:/media"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "traefik.enable" = "true";
                    "traefik.http.routers.sonarr.rule" = "Host(`sonarr.internal`)";
                    "traefik.http.routers.sonarr.entrypoints" = "web";
                    "traefik.http.services.sonarr.loadbalancer.server.port" = "8989";
                };
            };

            radarr = {
                image = "lscr.io/linuxserver/radarr:latest";
                autoStart = true;

                environmentFiles = [ "/containers/arr/arr.env" ];

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/radarr:/config"
                    "/tank/media:/media"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "traefik.enable" = "true";
                    "traefik.http.routers.radarr.rule" = "Host(`radarr.internal`)";
                    "traefik.http.routers.radarr.entrypoints" = "web";
                    "traefik.http.services.radarr.loadbalancer.server.port" = "7878";
                };
            };
        };
    };
}
