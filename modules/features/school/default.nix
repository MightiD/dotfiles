{
    flake.nixosModules.school = {pkgs, ...}: {
        environment.systemPackages = with pkgs; [
            rnote
            obsidian
        ];
    };
}
