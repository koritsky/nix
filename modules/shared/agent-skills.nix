{ lib, inputs, ... }:

# Agent skills (directories with a SKILL.md) for every agent, from pinned
# sources (flake inputs). Bump them with `nix flake update <input>`.
#
# Codex reads ~/.agents/skills, Antigravity ~/.gemini/config/skills, Claude
# Code ~/.claude/skills. Claude skips the sources it already gets elsewhere:
# Anthropic's skills are built in, and Yaak's come from the yaak-ai/claude-plugins
# marketplace (updog:gpu-placement, yaak-stack:yaak-stack).
#
# `link` structure: home-manager links each skill into place and leaves the
# rest of the folder alone (Rex's `rex` skill, Claude's `synced`). The default
# (symlink-tree) would take the folder over and delete them.
let
  sources = {
    rerun = {
      path = inputs.rerun-skills;
      subdir = "skills";
    };
    rust = {
      path = inputs.rust-skills;
      subdir = "skills";
    };
    copper = {
      path = inputs.copper-rs-skills;
      subdir = ".";
    };
    anthropic = {
      path = inputs.anthropic-skills;
      subdir = "skills";
      claude = false;
    };
    updog = {
      path = inputs.updog;
      subdir = "skills";
      claude = false;
    };
    yaak-stack = {
      path = inputs.yaak-stack;
      subdir = "skills";
      claude = false;
    };
    # Our own (../../skills). Claude only: they need claude.ai's artifact tools.
    own = {
      path = ../../skills;
      subdir = ".";
      only = [ "claude" ];
    };
  };

  # Top-level skill directories of a source.
  skillsIn =
    src:
    let
      dir = "${src.path}/${src.subdir}";
    in
    lib.filter (name: builtins.pathExists "${dir}/${name}/SKILL.md") (
      lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir))
    );
in
{
  programs.agent-skills = {
    enable = true;
    sources = lib.mapAttrs (_: src: { inherit (src) path subdir; }) sources;
    skills.explicit = lib.concatMapAttrs (
      from: src:
      lib.genAttrs (skillsIn src) (path: {
        inherit from path;
        agents =
          src.only or (
            [
              "agents"
              "antigravity"
            ]
            ++ lib.optional (src.claude or true) "claude"
          );
      })
    ) sources;
    # `link` needs static paths (relative to $HOME), not the targets' $HOME/...
    # defaults.
    targets =
      lib.mapAttrs
        (_: dest: {
          enable = true;
          structure = "link";
          inherit dest;
        })
        {
          agents = ".agents/skills";
          antigravity = ".gemini/config/skills";
          claude = ".claude/skills";
        };
  };
}
