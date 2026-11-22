{inputs, self, ...}: {
    flake.nixosModules.helperFunctions = {
        imports = with self.nixosModules; [
            containerDirectories
            containerNetworks
        ];
    };
}
