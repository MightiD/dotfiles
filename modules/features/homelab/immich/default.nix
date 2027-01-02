{
    flake.nixosModules.immich = { config, ...}: {
        containerDirs = [
            "/containers/immich"
            "/containers/immich/immich-machine-learning"
            "/containers/immich/cache"
        ];
        podmanNetworks = [ "immich" ];

        containerNetworks = {
            immich-server = [ "traefik" "immich" ];
            immich-machine-learning = [ "immich" ];
            immich-redis = [ "immich" ];
            immich-database = [ "immich" ];
        };

        sops = {
            secrets = {
                "immich/db-name" = {};
                "immich/db-user" = {};
                "immich/db-pass" = {};
            };
            templates."immich.env" = {
                content = ''
                    POSTGRES_PASSWORD=${config.sops.placeholder."immich/db-pass"}
                    DB_PASSWORD=${config.sops.placeholder."immich/db-pass"}

                    POSTGRES_USER=${config.sops.placeholder."immich/db-user"}
                    DB_USERNAME=${config.sops.placeholder."immich/db-user"}

                    POSTGRES_DB=${config.sops.placeholder."immich/db-name"}
                    DB_DATABASE_NAME=${config.sops.placeholder."immich/db-name"}
                '';
            };
        };


        virtualisation.oci-containers.containers = {
            immich-server = {
                image = "ghcr.io/immich-app/immich-server:v4";
                autoStart = true;

                environmentFiles = [ config.sops.templates."immich.env".path ];

                environment = {
                    TZ = "Europe/London";
                    DB_HOSTNAME = "immich-database";
                    REDIS_HOSTNAME = "immich-redis";
                };

                devices = [
                    "/dev/dri/:/dev/dri"
                ];

                volumes = [
                    "/tank/photos/upload:/data"
                    "/etc/localtime:/etc/localtime:ro"
                    "/containers/immich/cache:/cache"
                ];

                networks = [ "traefik" "immich" ];

                labels = {
                    "io.containers.autoupdate" = "registry";
                    "traefik.enable" = "true";
                    "traefik.http.routers.immich.rule" = "Host(`immich.internal`)";
                    "traefik.http.routers.immich.entrypoints" = "web";
                    "traefik.http.services.immich.loadbalancer.server.port" = "2283";
                };

                dependsOn = [
                    "immich-redis"
                    "immich-database"
                ];
            };

            immich-machine-learning = {
                image = "ghcr.io/immich-app/immich-machine-learning:v4";
                autoStart = true;

                devices = [
                    "/dev/dri/:/dev/dri"
                ];

                volumes = [
                    "/containers/immich/immich-machine-learning/:/cache"
                ];

                networks = [ "immich" ];

                labels."io.containers.autoupdate" = "registry";
            };

            immich-redis = {
                image = "docker.io/valkey/valkey:9@sha256:1789cb9924bde095461d6d1f4543deefa5929aaff7808a86f4b8f0f275a60b91";
                autoStart = true;

                networks = [ "immich" ];

                extraOptions = [
                    "--health-cmd=redis-cli ping | grep -q PONG || exit 1"
                ];

                labels."io.containers.autoupdate" = "registry";
            };

            immich-database = {
                image = "ghcr.io/immich-app/postgres:19-vectorchord1.5.0";
                autoStart = true;

                environmentFiles = [ config.sops.templates."immich.env".path ];

                environment = {
                    POSTGRES_INITDB_ARGS = "--data-checksums";
                    DB_STORAGE_TYPE = "HDD";
                };

                volumes = [
                    "/tank/photos/db:/var/lib/postgresql/data"
                ];

                extraOptions = [
                    "--shm-size=128m"
                ];

                networks = [ "immich" ];

                labels."io.containers.autoupdate" = "registry";
            };
        };
    };
}
