{ inputs, ... }:
inputs.mcp_python.skills
// {
    nixos-configuration = ./skills/nixos-configuration;
    cavecrew = "${inputs.caveman_skill}/skills/cavecrew";
    caveman = "${inputs.caveman_skill}/skills/caveman";
    caveman-commit = "${inputs.caveman_skill}/skills/caveman-commit";
    caveman-compress = "${inputs.caveman_skill}/skills/caveman-compress";
    caveman-help = "${inputs.caveman_skill}/skills/caveman-help";
    caveman-review = "${inputs.caveman_skill}/skills/caveman-review";
    caveman-stats = "${inputs.caveman_skill}/skills/caveman-stats";
    improve = "${inputs.improve_skill}/skills/improve";
    i-have-adhd = "${inputs.i_have_adhd_skill}/skills/i-have-adhd";
}
