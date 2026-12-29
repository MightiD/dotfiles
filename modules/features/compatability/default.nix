{
    flake.nixosModules.compatability = { pkgs, ... }: {
        programs.appimage = {
            enable = true;
            binfmt = true;

            package = pkgs.appimage-run.override {
                extraPkgs = pkgs: with pkgs; [
                    libepoxy
                    icu
                ];
            };
        };

        programs.nix-ld = {
            enable = true;

            libraries = with pkgs; [
                stdenv.cc.cc.lib
                zlib
                fuse3
                icu
                openssl
            ];
        };
    };
}
