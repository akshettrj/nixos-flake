{ lib, pkgs, ... }: {
    options.biryani.programs.cad = {
        enable = lib.mkEnableOption "CAD tooling for modelling 3D-printable parts";

        openscad_package = lib.mkOption {
            type = lib.types.package;
            default = pkgs.openscad-unstable;
            defaultText = "pkgs.openscad-unstable";
            description = ''
                OpenSCAD package for code-first models. The unstable build is
                the default because the 2021 stable release lacks the Manifold
                backend, which is much faster than CGAL.
            '';
        };

        viewer_package = lib.mkOption {
            type = lib.types.package;
            default = pkgs.f3d;
            defaultText = "pkgs.f3d";
            description = "Viewer that also renders STL, 3MF and STEP files to images without a window.";
        };

        solidcraft = {
            enable = lib.mkEnableOption "SolidCraft parametric CAD";

            package = lib.mkOption {
                type = lib.types.package;
                description = "SolidCraft package; it must provide both `solidcraft` and `solidcraft-cli`.";
            };

            mcp = {
                enable = lib.mkEnableOption "the SolidCraft MCP server for AI agents (requires `biryani.programs.ai.enable`)";

                allowed_paths = lib.mkOption {
                    type = lib.types.nonEmptyListOf lib.types.str;
                    description = ''
                        Folders the MCP server may read and write, passed as
                        `--allow-path`. They must already exist: the server
                        runs with `--require-allow-path`, so it refuses to
                        start when none of them do rather than silently
                        falling back to its default roots.
                    '';
                };
            };
        };
    };
}
