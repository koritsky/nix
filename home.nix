{ ... }:

{
  imports = [
    ./modules/profile.nix
    ./modules/shared/core.nix
    ./modules/shared/stylix.nix
    ./modules/shared/sops.nix
    ./modules/shared/zsh.nix
    ./modules/shared/git.nix
    ./modules/shared/helix.nix
    ./modules/shared/claude.nix
    ./modules/shared/codex.nix
    ./modules/shared/pi.nix
    ./modules/shared/verda.nix
    ./modules/shared/agent-skills.nix
    ./modules/shared/agent-context.nix
  ];
}
