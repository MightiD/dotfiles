{
    flake.nixosModules.pihole = { config, ...}: {
        containerDirs = [
            "/containers/pihole"
        ];

        containerNetworks.pihole = [ "traefik" ];

        virtualisation.oci-containers.containers.pihole = {
            image = "docker.io/pihole/pihole:latest";
            ports = [
                "192.168.0.69:53:53/tcp"
                "192.168.0.69:53:53/udp"
                "100.100.69.1:53:53/tcp"
                "100.100.69.1:53:53/udp"
            ];
            autoStart = true;

            volumes = [
                "/containers/pihole:/etc/pihole"
            ];

            environment = {
                TZ = "Europe/London";
                FTLCONF_dns_listeningMode = "ALL";
                FTLCONF_misc_dnsmasq_lines = "address=/internal/192.168.0.69";
            };

            extraOptions = [
                "--cap-add=NET_ADMIN"
                "--cap-add=SYS_TIME"
                "--cap-add=SYS_NICE"
            ];

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";

                "traefik.enable" = "true";
                "traefik.http.routers.pihole.rule" = "Host(`dns.internal`)";
                "traefik.http.routers.pihole.entrypoints" = "web";
                "traefik.http.services.pihole.loadbalancer.server.port" = "80";
            };
        };

        systemd.services."${config.virtualisation.oci-containers.backend}-pihole" = {
            after = [ "network-online.target" ];
            wants = [ "network-online.target" ];
            startLimitIntervalSec = 0;
            serviceConfig = {
                Restart = "on-failure";
                RestartSec = 5;
            };
        };
    };
}
