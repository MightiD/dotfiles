{
    flake.nixosModules.swap = {
        swapDevices = [
            {
                device = "/var/lib/swapfile";
                size = 8 * 1024;
            }
        ];

        zramSwap = {
            enable = true;
            memoryPercent = 50;
            algorithm = "zstd";
        };

        boot.kernel.sysctl = {
            "vm.swappiness" = 100;
        };
    };
}
