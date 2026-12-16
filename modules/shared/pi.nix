{ inputs, ... }:

# Pi coding agent. It reads ~/.agents/skills itself (agent-skills.nix), and its
# global prompt comes from agent-context.nix.
{
  programs.pi-coding-agent = {
    enable = true;
    # Real file merged with what's there, so Pi can save the chosen model etc.
    mutableSettings = true;
    # Through a fixed path: entries are matched by path, so a store path would
    # leave the old one behind on every bump.
    settings.packages = [ "./local/pi-rex-adapter" ];
  };

  home.file.".pi/agent/local/pi-rex-adapter".source = inputs.pi-rex-adapter;
}
