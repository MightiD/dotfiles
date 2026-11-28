{
    flake.nixosModules.pihole = {
        containerDirs = [
            "/containers/pihole"
        ];

        containerNetworks.pihole = [ "traefik" ];

        virtualisation.oci-containers.containers.pihole = {
            image = "pihole/pihole:latest";
            ports = [
                "192.168.0.255:53:53/tcp"
                "192.168.0.255:53:53/udp"
            ];
            autoStart = true;

            volumes = [
                "/containers/pihole:/etc/pihole"
            ];

            environment = {
                TZ = "Europe/London";
                FTLCONF_dns_listeningMode = "ALL";
                FTLCONF_misc_dnsmasq_lines = "address=/internal/192.168.0.255";
            };

            extraOptions = [
                "--cap-add=NET_ADMIN"
                "--cap-add=SYS_TIME"
                "--cap-add=SYS_NICE"
            ];

            networks = [ "traefik" ];

            labels = {
                "traefik.enable" = "true";
                "traefik.http.routers.pihole.rule" = "Host(`dns.internal`)";
                "traefik.http.routers.pihole.entrypoints" = "web";
                "traefik.http.services.pihole.loadbalancer.server.port" = "80";
            };
        };
    };
}
