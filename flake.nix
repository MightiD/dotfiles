{
    description = "My NixOS Configuration";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        # nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

        flake-parts.url = "github:hercules-ci/flake-parts";
        import-tree.url = "github:vic/import-tree";
        wrappers.url = "github:nix-community/nix-wrapper-modules";

        stylix = {
            url = "github:nix-community/stylix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    };

    outputs = inputs:
        inputs.flake-parts.lib.mkFlake {
            inherit inputs;
        } (inputs.import-tree ./modules);
}
