{...}: {
    flake.nixosModules.bootloader = {lib, pkgs, ...}: {
        boot = {
            loader = {
                timeout = 2;
                efi = {
                    canTouchEfiVariables = true;
                };
                systemd-boot = {
                    enable = true;
                    configurationLimit = 10;
                    memtest86.enable = true;
                    editor = false;
                };
            };

            plymouth = {
                enable = true;
                theme = "bgrt";
            };

            consoleLogLevel = 0;

            kernelParams = [
                "quiet"
                "splash"
                "udev.log_priority=3"
                "rd.systemd.show_status=auto"
            ];

            kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
        };

        environment.systemPackages = with pkgs; [
            sbctl
        ];
    };
}
