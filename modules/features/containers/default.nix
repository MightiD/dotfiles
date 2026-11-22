{inputs, moduleWithSystem, ...}: {
    flake.nixosModules.containers = moduleWithSystem({pkgs, ...}: {
        virtualisation = {
            containers = {
                enable = true;
            };

            podman = {
                enable = true;
                dockerCompat = true;

                autoPrune = {
                    enable = true;
                    dates = "weekly";
                };
            };

            oci-containers.backend = "podman";
        };

        environment.systemPackages = with pkgs; [
            docker-compose
            podman-tui
            lazydocker
        ];

        users.users.mightid.extraGroups = [ "podman" ];
    });
}
