{ config, lib, ... }: {
    config =
        let
            biryani_cad = config.biryani.programs.cad;
        in
        lib.mkIf biryani_cad.enable {
            # Mesh-analysis Python stays in the `cad` template's dev shell so a
            # global python3 never lands on PATH.
            environment.systemPackages = [
                biryani_cad.openscad_package
                biryani_cad.viewer_package
            ];
        };
}
