{
    flake.nixosModules.containerNetworks = { pkgs, lib, config, ... }: {
        options.podmanNetworks = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
        };

        options.containerNetworks = lib.mkOption {
            type = lib.types.attrsOf (lib.types.listOf lib.types.str);
            default = { };
        };

        config.systemd.services = (lib.listToAttrs (map (name: {
            name = "podman-${name}-network";
            value = {
                description = "Create the ${name} network";
                wantedBy = [ "multi-user.target" ];
                after = [ "network-online.target" ];
                wants = [ "network-online.target" ];
                serviceConfig = {
                    Type = "oneshot";
                    RemainAfterExit = true;
                    ExecStart = pkgs.writeShellScript "create-${name}-network" ''
                        ${pkgs.podman}/bin/podman network inspect ${name} >/dev/null 2>&1 \
                            || ${pkgs.podman}/bin/podman network create ${name}
                    '';
                };
            };
        }) config.podmanNetworks))
        //
        (lib.mapAttrs' (container: networks: {
            name = "podman-${container}";
            value = {
                after = map (n: "podman-${n}-network.service") networks;
                requires = map (n: "podman-${n}-network.service") networks;
            };
        }) config.containerNetworks);
    };
}
