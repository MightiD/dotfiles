{
    flake.nixosModules.gitea = {
        containerDirs = [
            "/containers/gitea"
        ];

        podmanNetworks = [ "gitea" ];

        containerNetworks = {
            gitea = [ "traefik" "gitea" ];
            gitea-db = [ "gitea" ];
        };

        virtualisation.oci-containers.containers = {
            gitea = {
                image = "docker.gitea.com/gitea:latest";
                autoStart = true;

                environmentFiles = [ /containers/gitea/gitea.env ];

                environment = {
                    USER_UID = "1000";
                    USER_GID = "1000";
                    GITEA__database__TYPE = "postgres";
                    GITEA__database__HOST = "gitea-db:5432";
                };

                volumes = [
                    "/tank/git/git:/data"
                    "/etc/localtime:/etc/localtime:ro"
                ];

                networks = [ "traefik" "gitea" ];

                labels = {
                    "io.containers.autoupdate" = "registry";

                    "traefik.enable" = "true";
                    "traefik.http.routers.git.rule" = "Host(`git.internal`)";
                    "traefik.http.routers.git.entrypoints" = "web";
                    "traefik.http.services.git.loadbalancer.server.port" = "3000";
                };

                dependsOn = [
                    "gitea-db"
                ];
            };

            gitea-db = {
                image = "docker.io/library/postgres:14";
                autoStart = true;

                volumes = [
                    "/tank/git/postgres/:/var/lib/postgresql/data"
                ];

                networks = [ "gitea" ];

                labels."io.containers.autoupdate" = "registry";
            };
        };
    };
}
