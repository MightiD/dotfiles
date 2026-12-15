{inputs, moduleWithSystem, ...}: {
    flake.nixosModules.cad = moduleWithSystem({pkgs, ...}: {
        environment.systemPackages = with pkgs; [
            orca-slicer
            arduino-ide
            kicad
        ];
    });
}
