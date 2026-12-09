{
    flake.nixosModules.tsExits = { config, lib, pkgs, ... }:
    let
        piaWgConfig = pkgs.buildGoModule {
            pname = "pia-wg-config";
            version = "unstable";

            src = pkgs.fetchFromGitHub {
                owner = "kylegrantlucas";
                repo = "pia-wg-config";
                rev = "a950a6e";
                hash = "sha256-xPaTTvT4OyHLusLnKcl5OjAkX1kq1qqtONWH7qWwR6A=";
            };

            vendorHash = "sha256-tv3wqCMV7ikoaGb8YMkJepaJgR2IXgY5f79t5uy/awc=";
            proxyVendor = true;

            meta = {
                mainProgram = "pia-wg-config";
            };
        };

        rawConfig = builtins.fromJSON (builtins.readFile "/containers/ts-exits/config.json" );

        piaUsername = rawConfig.pia.username;
        piaPassword = rawConfig.pia.password;

        regions = rawConfig.regions or [];

        mkRegion = region: {
            "gluetun-${region.name}" = {
                image = "docker.io/qmcgaw/gluetun:latest";
                autoStart = true;

                environment = {
                    VPN_SERVICE_PROVIDER = "custom";
                    VPN_TYPE = "wireguard";

                    DNS_ADDRESS = "1.1.1.1";
                    DOT = "off";
                    HEALTH_RESTART_VPN = "off";

                    FIREWALL_OUTBOUND_SUBNETS = "100.64.0.0/10";
                };

                volumes = [
                    "/containers/ts-exits/${region.name}/gluetun/wg0.conf:/gluetun/wireguard/wg0.conf:ro"
                ];

                extraOptions = [
                    "--cap-add=NET_ADMIN"
                    "--device=/dev/net/tun:/dev/net/tun"
                    "--sysctl=net.ipv4.ip_forward=1"
                    "--sysctl=net.ipv6.conf.all.forwarding=1"
                    "--sysctl=net.ipv4.conf.all.src_valid_mark=1"
                ];
            };

            "ts-${region.name}" = {
                image = "ghcr.io/tailscale/tailscale:latest";
                autoStart = true;
                dependsOn = [ "gluetun-${region.name}" ];

                environment = {
                    TS_AUTHKEY = region.tsAuthKey;
                    TS_HOSTNAME = region.hostname;
                    TS_USERSPACE = "false";
                    TS_STATE_DIR = "/var/lib/tailscale";
                    TS_EXTRA_ARGS = "--advertise-exit-node --accept-dns=false";
                    TS_DEBUG_FIREWALL_MODE = "nftables";
                };

                volumes = [
                    "/containers/ts-exits/${region.name}/tailscale:/var/lib/tailscale"
                ];

                extraOptions = [
                    "--network=container:gluetun-${region.name}"
                    "--device=/dev/net/tun:/dev/net/tun"
                    "--cap-add=NET_ADMIN"
                    "--cap-add=NET_RAW"
                ];
            };
        };

        mkRefreshService = region: {
            "pia-wg-refresh-${region.name}" = {
                description = "Refresh PIA WireGuard config (${region.name})";
                serviceConfig = {
                    Type = "oneshot";
                    ExecStart = pkgs.writeShellScript "pia-wg-refresh-${region.name}" ''
                        set -euo pipefail

                        ${piaWgConfig}/bin/pia-wg-config \
                            -r ${region.region} \
                            -o /containers/ts-exits/${region.name}/gluetun/wg0.conf \
                            -v \
                            ${piaUsername} \
                            ${piaPassword}
                    '';
                };
            };
        };

        mkRefreshTimer = region: {
            "pia-wg-refresh-${region.name}" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                    OnCalendar = "daily";
                    Persistent = true;
                    RandomizedDelaySec = "45m";
                };
            };
        };

        mkCgnatRule = region: {
            "ts-cgnat-rule-${region.name}" = {
                description = "Add high-priority CGNAT → table 52 rule (${region.name})";
                after = [
                    "podman-ts-${region.name}.service"
                    "podman-gluetun-${region.name}.service"
                ];
                requires = [ "podman-ts-${region.name}.service" ];
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                    Type = "oneshot";
                    RemainAfterExit = true;
                    ExecStart = pkgs.writeShellScript "ts-cgnat-rule-${region.name}" ''
                        set -euo pipefail
                        sleep 4
                        ${pkgs.podman}/bin/podman exec "ts-${region.name}" \
                         ip rule add to 100.64.0.0/10 lookup 52 priority 97 || true
                    '';
                };
            };
        };
    in
    {
        containerDirs = [ "/containers/ts-exits" ]
            ++ map (r: "/containers/ts-exits/${r.name}") regions
            ++ map (r: "/containers/ts-exits/${r.name}/gluetun") regions
            ++ map (r: "/containers/ts-exits/${r.name}/tailscale") regions;

        networking.firewall.checkReversePath = "loose";

        systemd.services = lib.mkMerge (
            (map mkRefreshService regions)
            ++ (map mkCgnatRule regions)
            ++ (map (region : {
                "pia-wg-refresh-${region.name}" = {
                    after = [ "network-online.target" ];
                    wants = [ "network-online.target" ];
                };

                "podman-gluetun-${region.name}" = {
                    requires = [ "pia-wg-refresh-${region.name}.service" ];
                    after = [ "pia-wg-refresh-${region.name}.service" ];
                };
            }) regions)
        );

        systemd.timers = lib.mkMerge (map mkRefreshTimer regions);

        boot.kernel.sysctl = {
            "net.ipv4.ip_forward" = 1;
            "net.ipv6.conf.all.forwarding" = 1;
        };

        virtualisation.oci-containers.containers = lib.mkMerge (map mkRegion regions);

        environment.systemPackages = [ piaWgConfig ];
    };
}
