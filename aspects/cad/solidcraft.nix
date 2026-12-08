{ config, lib, ... }: {
    config =
        let
            biryani_cad = config.biryani.programs.cad;
            solidcraft = biryani_cad.solidcraft;
        in
        lib.mkIf (biryani_cad.enable && solidcraft.enable) (
            lib.mkMerge [
                { environment.systemPackages = [ solidcraft.package ]; }
                (lib.mkIf solidcraft.mcp.enable {
                    assertions = [
                        {
                            assertion = config.biryani.programs.ai.enable;
                            message = "biryani.programs.cad.solidcraft.mcp needs biryani.programs.ai.enable, which publishes MCP servers to the AI tools.";
                        }
                    ];

                    # Auto mode: bridges to a running desktop window when its
                    # "Let AI agents connect" preference is on, else headless.
                    # No --allow-any-path: upstream advises it only when every
                    # prompt and tool call is trusted.
                    biryani.programs.ai.mcpServers.solidcraft = {
                        command = lib.getExe' solidcraft.package "solidcraft-cli";
                        args = [
                            "mcp"
                        ]
                        ++ lib.concatMap (path: [
                            "--allow-path"
                            path
                        ]) solidcraft.mcp.allowed_paths
                        ++ [ "--require-allow-path" ];
                    };
                })
            ]
        );
}
