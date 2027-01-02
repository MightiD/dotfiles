{
    flake.nixosModules.ddns = { config, ...}: {
        containerDirs = [
            "/containers/ddns"
        ];

        sops = {
            secrets = {
                "ddns/key" = {};
                "ddns/zone" = {};
                "ddns/sub" = {};
                "ddns/proxied" = {};
            };
            templates."ddns.env" = {
                content = ''
                    API_KEY=${config.sops.placeholder."ddns/key"}
                    ZONE=${config.sops.placeholder."ddns/zone"}
                    SUBDOMAIN=${config.sops.placeholder."ddns/sub"}
                    PROXIED=${config.sops.placeholder."ddns/proxied"}
                '';
            };
        };

        virtualisation.oci-containers.containers.ddns = {
            image = "docker.io/oznu/cloudflare-ddns:latest";
            autoStart = true;

            environmentFiles = [ config.sops.templates."ddns.env".path ];

            labels."io.containers.autoupdate" = "registry";
        };
    };
}
