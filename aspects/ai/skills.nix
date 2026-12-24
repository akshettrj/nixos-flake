{ inputs, ... }:
let
    # Skills a Claude plugin repo publishes, keyed by directory name. Reading
    # the manifest leaves out the repo's unpublished and in-progress skills.
    pluginSkills =
        src:
        builtins.listToAttrs (
            map (path: {
                name = baseNameOf path;
                value = "${src}/${path}";
            }) (builtins.fromJSON (builtins.readFile "${src}/.claude-plugin/plugin.json")).skills
        );
in
inputs.mcp_python.skills
# Left out: unprefixed, it would shadow Claude Code's built-in /code-review.
// removeAttrs (pluginSkills inputs.mattpocock_skills) [ "code-review" ]
// {
    nixos-configuration = ./skills/nixos-configuration;
    personal-knowledgebase = ./skills/personal-knowledgebase;
    cavecrew = "${inputs.caveman_skill}/skills/cavecrew";
    caveman = "${inputs.caveman_skill}/skills/caveman";
    caveman-commit = "${inputs.caveman_skill}/skills/caveman-commit";
    caveman-compress = "${inputs.caveman_skill}/skills/caveman-compress";
    caveman-help = "${inputs.caveman_skill}/skills/caveman-help";
    caveman-review = "${inputs.caveman_skill}/skills/caveman-review";
    caveman-stats = "${inputs.caveman_skill}/skills/caveman-stats";
    improve = "${inputs.improve_skill}/skills/improve";
    i-have-adhd = "${inputs.i_have_adhd_skill}/skills/i-have-adhd";
    ponytail = "${inputs.ponytail_skill}/skills/ponytail";
    ponytail-audit = "${inputs.ponytail_skill}/skills/ponytail-audit";
    ponytail-debt = "${inputs.ponytail_skill}/skills/ponytail-debt";
    ponytail-gain = "${inputs.ponytail_skill}/skills/ponytail-gain";
    ponytail-help = "${inputs.ponytail_skill}/skills/ponytail-help";
    ponytail-review = "${inputs.ponytail_skill}/skills/ponytail-review";
}
