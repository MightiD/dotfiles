{...}: {
    flake.nixosModules.zfs = {
        boot.supportedFilesystems = [ "zfs" ];

        networking.hostId = "42069420";

        boot.zfs.extraPools = [ "tank" ];

        services.zfs.autoScrub.enable = true;
    };
}
