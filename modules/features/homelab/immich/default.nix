{
    flake.nixosModules.immich = {
        containerDirs = [
            "/containers/immich/immich-machine-learning"
            "/containers/immich"
        ];
        podmanNetworks = [ "immich" ];

        containerNetworks = {
            immich-server = [ "traefik" "immich" ];
            immich-machine-learning = [ "immich" ];
            immich-redis = [ "immich" ];
            immich-database = [ "immich" ];
        };

        virtualisation.oci-containers.containers = {
            immich-server = {
                image = "ghcr.io/immich-app/immich-server:v3";
                autoStart = true;

                environmentFiles = [ /containers/immich/immich.env ];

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
                ];

                networks = [ "traefik" "immich" ];

                labels = {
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
                image = "ghcr.io/immich-app/immich-machine-learning:v3";
                autoStart = true;

                environment = {
                    MACHINE_LEARNING_MODEL_REVISION = "v2";
                };

                devices = [
                    "/dev/dri/:/dev/dri"
                ];

                volumes = [
                    "/containers/immich/immich-machine-learning/:/cache"
                ];

                networks = [ "immich" ];
            };

            immich-redis = {
                image = "docker.io/valkey/valkey:9@sha256:3add1a336a920ea54770a001ab6feb3da5fceea96a40373a3a2cd469b815f0b7";
                autoStart = true;

                networks = [ "immich" ];

                extraOptions = [
                    "--health-cmd=redis-cli ping | grep -q PONG || exit 1"
                ];
            };

            immich-database = {
                image = "ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0@sha256:bcf63357191b76a916ae5eb93464d65c07511da41e3bf7a8416db519b40b1c23";
                autoStart = true;

                environmentFiles = [ /containers/immich/immich.env ];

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
            };
        };
    };
}
