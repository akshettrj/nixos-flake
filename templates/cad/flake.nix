{
    description = "3D-printable models in OpenSCAD";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        flake-utils.url = "github:numtide/flake-utils";
    };

    outputs =
        { nixpkgs, flake-utils, ... }:
        flake-utils.lib.eachDefaultSystem (
            system:
            let
                pkgs = nixpkgs.legacyPackages.${system};

                # check.py: trimesh reads 3MF through networkx and lxml.
                python = pkgs.python3.withPackages (
                    ps: with ps; [
                        lxml
                        manifold3d
                        networkx
                        numpy
                        trimesh
                    ]
                );
            in
            {
                formatter = pkgs.alejandra;

                devShells.default = pkgs.mkShell {
                    name = "cad";
                    packages = [
                        # The 2021 stable release has no Manifold backend.
                        pkgs.openscad-unstable
                        pkgs.f3d
                        python
                    ];

                    # Fixed fonts so text() renders identically on every machine.
                    FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.liberation_ttf ]; };
                };
            }
        );
}
