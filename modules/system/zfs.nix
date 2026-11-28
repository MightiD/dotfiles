{...}: {
    flake.nixosModules.zfs = {config, lib, ...}: {
        boot = {
            supportedFilesystems = [ "zfs" ];
            kernelPackages = lib.mkForce config.boot.zfs.package.latestCompatibleLinuxPackages;
        };

        networking.hostId = "42069420";

        boot.zfs = {
            extraPools = [ "tank" ];
            forceImportRoot = false;
        };

        services.zfs.autoScrub.enable = true;
    };
}
