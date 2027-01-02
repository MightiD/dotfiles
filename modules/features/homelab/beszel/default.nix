{
    flake.nixosModules.beszel = { pkgs, lib, config, ... }: {
        containerDirs = [
            "/containers/beszel"
            "/containers/beszel/beszel_data"
            "/containers/beszel/beszel_agent_data"
        ];

        containerNetworks.beszel = [ "traefik" ];

        sops = {
            secrets = {
                "beszel/key" = {};
                "beszel/token" = {};
            };
            templates."beszel.env" = {
                content = ''
                    KEY=${config.sops.placeholder."beszel/key"}
                    TOKEN=${config.sops.placeholder."beszel/token"}
                '';
            };
        };

        virtualisation.oci-containers.containers.beszel = {
            image = "docker.io/henrygd/beszel:latest";
            autoStart = true;

            volumes = [
                "/containers/beszel/beszel_data:/beszel_data"
            ];

            environment = {
                APP_URL = "http://beszel.internal";
            };

            networks = [ "traefik" ];

            labels = {
                "io.containers.autoupdate" = "registry";

                "traefik.enable" = "true";
                "traefik.http.routers.beszel.rule" = "Host(`beszel.internal`)";
                "traefik.http.routers.beszel.entrypoints" = "web";
                "traefik.http.services.beszel.loadbalancer.server.port" = "8090";
            };
        };

        services.beszel.agent = {
            enable = true;

            smartmon.enable = true;
            extraPath = with pkgs; [
                zfs
            ];

            environment = {
                HUB_URL = "http://beszel.internal";
                DOCKER_HOST = "unix:///run/podman/podman.sock";
                ZFS_INTERVAL = "15m";
                GPU_COLLECTOR = [ "intel_gpu_top" ];
            };

            environmentFile = config.sops.templates."beszel.env".path;
        };

        systemd.services.beszel-agent.serviceConfig = {
            SupplementaryGroups = [ "podman" ];
            AmbientCapabilities = [ "CAP_PERFMON" ];
            PrivateUsers = lib.mkForce false;
            PrivateDevices = lib.mkForce false;
            SystemCallFilter = lib.mkForce [
                "@system-service"
                "perf_event_open"
            ];
            DeviceAllow = [
                "/dev/zfs rw"
                "/dev/dri/card0 rw"
                "/dev/dri/renderD128 rw"
            ];
        };
    };
}

