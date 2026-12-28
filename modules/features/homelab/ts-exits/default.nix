{
    flake.nixosModules.tsExits = { config, lib, pkgs, ... }:
    let
        rawConfig = builtins.fromJSON (builtins.readFile "/containers/ts-exits/config.json" );

        piaUsername = rawConfig.pia.username;
        piaPassword = rawConfig.pia.password;
        tsAuthKey = rawConfig.tsAuthKey or "";
        lanNetworks = rawConfig.lanNetworks or [ "192.168.0.0/16" ];
        regions = rawConfig.regions or [];

        mkRegion = region: {
            "pia-exit-${region.name}" = {
                image = "ghcr.io/latticelabs-au/tailscale-pia-exit:latest";
                autoStart = true;

                environment = {
                    LOC = region.loc;
                    USER = piaUsername;
                    PASS = piaPassword;

                    TS_HOSTNAME = region.hostname or "vpn-exit-${region.name}";

                    LOCAL_NETWORK  = lib.concatStringsSep "," (lanNetworks);

                    VPNDNS = "100.100.69.1";
                    TS_AUTHKEY = tsAuthKey;
                };

                volumes = [
                    "/containers/ts-exits/${region.name}/pia:/pia"
                    "/containers/ts-exits/${region.name}/tailscale:/var/lib/tailscale"
                ];

                extraOptions = [
                    "--cap-add=NET_ADMIN"
                    "--device=/dev/net/tun:/dev/net/tun"
                    "--sysctl=net.ipv4.ip_forward=1"
                    "--sysctl=net.ipv6.conf.all.forwarding=1"
                    "--sysctl=net.ipv4.conf.all.src_valid_mark=1"
                ];

                labels."io.containers.autoupdate" = "registry";
            };
        };

    in
    {
        containerDirs = [ "/containers/ts-exits" ]
            ++ map (r: "/containers/ts-exits/${r.name}") regions
            ++ map (r: "/containers/ts-exits/${r.name}/pia") regions
            ++ map (r: "/containers/ts-exits/${r.name}/tailscale") regions;

        networking.firewall.checkReversePath = "loose";

        boot.kernel.sysctl = {
            "net.ipv4.ip_forward" = 1;
            "net.ipv6.conf.all.forwarding" = 1;
        };

        virtualisation.oci-containers.containers = lib.mkMerge (map mkRegion regions);
    };
}

