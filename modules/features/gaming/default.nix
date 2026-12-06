{ inputs, ...}: {
    flake.nixosModules.gaming = { pkgs, ... }: {
        programs.steam.enable = true;

        environment.systemPackages = with pkgs; [
            gamescope
            prismlauncher
            epic-games-launcher
        ];

        imports = [
            inputs.cachyos.nixosModules.cachyos-eac
            inputs.cachyos.nixosModules.epic-eac
        ];

        nixpkgs.overlays = [
            inputs.cachyos.overlays.pinned
        ];

        cachyos-eac.enable = true;
        services.epic-eac.enable = true;
    };
}
