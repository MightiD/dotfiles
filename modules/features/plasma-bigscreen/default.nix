{ self, ...}: {
    flake.nixosModules.plasmaBigscreen = { pkgs, ... }: {
        imports = with self.nixosModules; [ firefox ];

        services.desktopManager.plasma6.enable = true;
        services.displayManager.sessionPackages = [ pkgs.kdePackages.plasma-bigscreen ];
        services.displayManager.defaultSession = "plasma-bigscreen-wayland";
        services.displayManager.autoLogin.user = "mightid";
        services.displayManager.sddm = {
            enable = true;
            wayland.enable = true;
            autoLogin.relogin = true;
        };

        environment.systemPackages = with pkgs; [
            jellyfin-media-player
            kdePackages.plasma-bigscreen
        ];

        programs.kdeconnect.enable = true;

        services.orca.enable = false;
        services.geoclue2.enable = false;
        programs.kde-pim.enable = false;
        services.fwupd.enable = false;

        environment.plasma6.excludePackages = with pkgs.kdePackages; [
            dolphin
            kate
            okular
            gwenview
            elisa
            ark
            spectacle
            khelpcenter
            krdp
            konsole
        ];

        systemd.sleep.settings.Sleep = {
            AllowSuspend = "no";
            AllowHibernation = "no";
            AllowHybridSleep = "no";
            AllowSuspendThenHibernate = "no";
        };
        services.logind.settings.Login = {
            IdleAction = "ignore";
        };
        hardware.bluetooth.enable = true;

        services.pipewire.pulse.enable = true;
        services.pipewire.alsa.enable = true;
    };
}
