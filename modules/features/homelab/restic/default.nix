{ moduleWithSystem, ... }: {
    perSystem = { pkgs, ... }: {
        packages.resticBackup = pkgs.writeShellApplication {
            name = "resticBackup";
            runtimeInputs = with pkgs; [restic curl jq coreutils];
            text = ''
                #!/usr/bin/env bash
                set -euo pipefail

                ENV_FILE="''${1:-$HOME/.config/restic/.env}"
                # shellcheck source=/dev/null
                . "$ENV_FILE"

                LOG_DIR="''${HOME}/.cache/restic"
                LOG="''${LOG_DIR}/backup.log"
                mkdir -p "$LOG_DIR"
                rm -f "$LOG"

                notify() {
                    local msg="$1"
                    local max=1900

                    if [ ''${#msg} -gt $max ]; then
                        msg="''${msg:0:$max}…

                    [truncated — full output is in $LOG]"
                    fi

                    curl -s -H "Content-Type: application/json" \
                        -X POST -d "{\"content\": $(jq -Rs . <<< "$msg")}" "$DISCORD_WEBHOOK" > /dev/null
                }

                notify "Restic backup started at $(date '+%Y-%m-%d %H:%M')"

                printf '%s\n' "$(date '+%Y-%m-%d %H:%M')" >> "$LOG"

                BACKUP_OUTPUT=$(restic -r "$REPO" backup "''${DATA[@]}" "''${EXCLUDES[@]}" 2>&1) || true
                printf '%s\n' "$BACKUP_OUTPUT" >> "$LOG"
                notify "$BACKUP_OUTPUT"

                restic -r "$REPO" forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune >> "$LOG" 2>&1
            '';
        };
    };

    flake.nixosModules.resticBackup = moduleWithSystem ({ self', ... }: { config, ...}: {
        environment.systemPackages = [self'.packages.resticBackup];

        sops = {
            secrets = {
                "restic/password" = {};
                "restic/webhook" = {};
                "restic/b2/accountId" = {};
                "restic/b2/accountKey" = {};
                "restic/repo" = {};
            };
            templates."restic.env" = {
                content = ''
                    export DISCORD_WEBHOOK="${config.sops.placeholder."restic/webhook"}"
                    export RESTIC_PASSWORD="${config.sops.placeholder."restic/password"}"
                    export B2_ACCOUNT_KEY="${config.sops.placeholder."restic/b2/accountKey"}"
                    export B2_ACCOUNT_ID="${config.sops.placeholder."restic/b2/accountId"}"
                    export REPO="${config.sops.placeholder."restic/repo"}"

                    DATA=(
                        "/tank/files"
                        "/tank/photos"
                        "/containers"
                    )
                    EXCLUDES=()
                '';
            };
        };

        systemd.services.resticBackup = {
            description = "Restic backup";
            serviceConfig = {
                Type = "oneshot";
                User = "root";
                Environment = "HOME=/root";
                ExecStart = "${self'.packages.resticBackup}/bin/resticBackup ${config.sops.templates."restic.env".path}";
            };
        };

        systemd.timers.resticBackup = {
            description = "Restic backup timer";
            wantedBy = ["timers.target"];
            timerConfig = {
                OnCalendar = "Sat *-*-* 03:00:00";
                Persistent = true;
                RandomizedDelaySec = "10m";
            };
        };
    });
}
