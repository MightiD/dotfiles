{
    flake.nixosModules.gitea = { config, ...}: {
        podmanNetworks = [ "gitea" ];

        containerNetworks = {
            gitea = [ "traefik" "gitea" ];
            gitea-db = [ "gitea" ];
        };

        sops = {
            secrets = {
                "gitea/db-name" = {};
                "gitea/db-user" = {};
                "gitea/db-pass" = {};
            };
            templates."gitea.env" = {
                content = ''
                    POSTGRES_PASSWORD=${config.sops.placeholder."gitea/db-pass"}
                    GITEA__database__PASSWD=${config.sops.placeholder."gitea/db-pass"}

                    POSTGRES_USER=${config.sops.placeholder."gitea/db-user"}
                    GITEA__database__USER=${config.sops.placeholder."gitea/db-user"}

                    POSTGRES_DB=${config.sops.placeholder."gitea/db-name"}
                    GITEA__database__NAME=${config.sops.placeholder."gitea/db-name"}
                '';
            };
        };

        virtualisation.oci-containers.containers = {
            gitea = {
                image = "docker.gitea.com/gitea:latest";
                autoStart = true;

                environmentFiles = [ config.sops.templates."gitea.env".path ];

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
