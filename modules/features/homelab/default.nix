{ self, ...}: {
    flake.nixosModules.homelabContainers = { pkgs, ... }: {
        imports = with self.nixosModules; [
            helperFunctions

            ddns
            traefik
            pihole
            jellyfin
            immich
            gitea
            arr
            tsExits
            portainer
            memos
            beszel
        ];

        systemd.timers."podman-auto-update" = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
                OnCalendar = "*-*-* 03:00:00";
                Persistent = true;
                RandomizedDelaySec = "15m";
            };
        };
    };
}
