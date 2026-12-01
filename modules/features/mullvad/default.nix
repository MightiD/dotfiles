{inputs, moduleWithSystem, ...}: {
    flake.nixosModules.mullvad = moduleWithSystem({pkgs, ...}: {
        services.mullvad-vpn = {
            enable = true;
            package = pkgs.mullvad-vpn;
        };
    });
}
