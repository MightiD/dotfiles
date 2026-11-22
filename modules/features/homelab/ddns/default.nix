{
    flake.nixosModules.ddns = {
        containerDirs = [
            "/containers/ddns"
        ];

        virtualisation.oci-containers.containers.ddns = {
            image = "oznu/cloudflare-ddns:latest";
            autoStart = true;

            environmentFiles = [ "/containers/ddns/ddns.env" ];
        };
    };
}
