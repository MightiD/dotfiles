{ inputs, ... }: {
    flake.nixosModules.sops = { pkgs, ... }: {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        environment.systemPackages = with pkgs; [
            sops
            age
        ];

        sops = {
            age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

            defaultSopsFile = ./../../../secrets/secrets.yaml;
        };
    };
}
