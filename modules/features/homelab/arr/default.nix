{
    flake.nixosModules.arr = { config, ...}: {
        containerDirs = [
            "/containers/arr"
            "/containers/arr/piaVpn"
            "/containers/arr/piaVpn/pia"
            "/containers/arr/piaVpn/pia-shared"
            "/containers/arr/qbittorrent"
            "/containers/arr/prowlarr"
            "/containers/arr/sonarr"
            "/containers/arr/radarr"
        ];
        podmanNetworks = [ "arr" ];

        containerNetworks = {
            sonarr = [ "arr" "traefik" ];
            radarr = [ "arr" "traefik" ];
        };

        sops = {
            secrets = {
                "arr/user" = {};
                "arr/pass" = {};
                "arr/loc" = {};
            };
            templates."arr.env" = {
                content = ''
                    USER=${config.sops.placeholder."arr/user"}
                    PASS=${config.sops.placeholder."arr/pass"}
                    LOC=${config.sops.placeholder."arr/loc"}
                '';
            };
        };

        virtualisation.oci-containers.containers = {
            piaVpn = {
                image = "docker.io/thrnz/docker-wireguard-pia";
                autoStart = true;

                environmentFiles = [ config.sops.templates."arr.env".path ];

                environment = {
                    TZ = "Europe/London";
                    PUID = "1000";
                    PGID = "1000";

                    # Dont like this (potential dns leaks) but cant resolve
                    # other containers in the network otherwise
                    VPNDNS = "0";
                };

                extraOptions = [
                    "--cap-add=NET_ADMIN"
                    "--sysctl=net.ipv4.conf.all.src_valid_mark=1"
                    "--sysctl=net.ipv6.conf.default.disable_ipv6=1"
                    "--sysctl=net.ipv6.conf.all.disable_ipv6=1"
                    "--sysctl=net.ipv6.conf.lo.disable_ipv6=1"
                ];

                volumes = [
                    "/containers/arr/piaVpn/pia:/pia"
                    "/containers/arr/piaVpn/pia-shared:/pia-shared"
                ];

                devices = [
                    "/dev/net/tun:/dev/net/tun"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "io.containers.autoupdate" = "registry";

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

                environment = {
                    TZ = "Europe/London";
                    PUID = "1000";
                    PGID = "1000";
                    WEBUI_PORT = "8080";
                };

                volumes = [
                    "/containers/arr/qbittorrent:/config"
                    "/tank/media:/media"
                ];

                dependsOn = [ "piaVpn" ];

                extraOptions = [
                    "--network=container:piaVpn"
                ];

                labels = {
                    "io.containers.autoupdate" = "registry";
                };
            };

            prowlarr = {
                image = "lscr.io/linuxserver/prowlarr:latest";
                autoStart = true;

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/prowlarr:/config"
                ];

                dependsOn = [ "piaVpn" ];

                extraOptions = [
                    "--network=container:piaVpn"
                ];

                labels = {
                    "io.containers.autoupdate" = "registry";
                };
            };

            sonarr = {
                image = "lscr.io/linuxserver/sonarr:latest";
                autoStart = true;

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/sonarr:/config"
                    "/tank/media:/media"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "io.containers.autoupdate" = "registry";

                    "traefik.enable" = "true";
                    "traefik.http.routers.sonarr.rule" = "Host(`sonarr.internal`)";
                    "traefik.http.routers.sonarr.entrypoints" = "web";
                    "traefik.http.services.sonarr.loadbalancer.server.port" = "8989";
                };
            };

            radarr = {
                image = "lscr.io/linuxserver/radarr:latest";
                autoStart = true;

                volumes = [
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/arr/radarr:/config"
                    "/tank/media:/media"
                ];

                networks = [ "traefik" "arr" ];

                labels = {
                    "io.containers.autoupdate" = "registry";

                    "traefik.enable" = "true";
                    "traefik.http.routers.radarr.rule" = "Host(`radarr.internal`)";
                    "traefik.http.routers.radarr.entrypoints" = "web";
                    "traefik.http.services.radarr.loadbalancer.server.port" = "7878";
                };
            };
        };
    };
}

