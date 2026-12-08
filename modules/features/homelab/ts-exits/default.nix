{
    flake.nixosModules.tsExits = { config, lib, pkgs, ... }:
    let
        rawConfig = builtins.fromJSON (builtins.readFile ./config.json );

        piaUsername = rawConfig.pia.username;
        piaPassword = rawConfig.pia.password;

        regions = rawConfig.regions or [];

        mkRegion = region: {
            "gluetun-${region.name}" = {
                image = "docker.io/qmcgaw/gluetun:latest";
                autoStart = true;

                environment = {
                    VPN_SERVICE_PROVIDER = "private internet access";
                    OPENVPN_USER = piaUsername;
                    OPENVPN_PASSWORD = piaPassword;
                    SERVER_REGIONS = region.region;
                    FIREWALL_OUTBOUND_SUBNETS = "100.64.0.0/10";

                    UPDATER_PERIOD = "24h";
                };

                volumes = [
                    "/containers/ts-exits/${region.name}/gluetun:/gluetun"
                ];

                extraOptions = [
                    "--cap-add=NET_ADMIN"
                    "--device=/dev/net/tun:/dev/net/tun"
                    "--sysctl=net.ipv4.ip_forward=1"
                    "--sysctl=net.ipv6.conf.all.forwarding=1"
                ];
            };

            "ts-${region.name}" = {
                image = "ghcr.io/tailscale/tailscale:latest";
                autoStart = true;
                dependsOn = [ "gluetun-${region.name}" ];

                environment = {
                    TS_AUTHKEY = region.tsAuthKey;
                    TS_HOSTNAME = region.hostname;
                    TS_USERSPACE = "true";
                    TS_STATE_DIR = "/var/lib/tailscale";
                    TS_EXTRA_ARGS = "--advertise-exit-node --accept-dns=false";
                };

                volumes = [
                    "/containers/ts-exits/${region.name}/tailscale:/var/lib/tailscale"
                ];

                extraOptions = [
                    "--network=container:gluetun-${region.name}"
                ];
            };
        };
    in
    {
        containerDirs = [ "/containers/ts-exits" ]
            ++ map (r: "/containers/ts-exits/${r.name}/gluetun") regions
            ++ map (r: "/containers/ts-exits/${r.name}/tailscale") regions;

        networking.firewall.checkReversePath = "loose";

        boot.kernel.sysctl = {
            "net.ipv4.ip_forward" = 1;
            "net.ipv6.conf.all.forwarding" = 1;
        };

        virtualisation.oci-containers.containers = lib.mkMerge (map mkRegion regions);
    };
}
