{
    flake.nixosModules.ddns = {
        containerDirs = [
            "/containers/ddns"
        ];

        virtualisation.oci-containers.containers.ddns = {
            image = "docker.io/oznu/cloudflare-ddns:latest";
            autoStart = true;

            environmentFiles = [ "/containers/ddns/ddns.env" ];

            labels."io.containers.autoupdate" = "registry";
        };
    };
}
