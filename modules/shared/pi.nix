{
  inputs,
  lib,
  pkgs,
  ...
}:

# Pi coding agent. It reads ~/.agents/skills itself (agent-skills.nix), and its
# global prompt comes from agent-context.nix.
{
  programs.pi-coding-agent = {
    enable = true;
    # Backport the nixpkgs bump until our lock includes Pi 1.10.0.
    package =
      if lib.versionAtLeast pkgs.pi-coding-agent.version "1.10.0" then
        pkgs.pi-coding-agent
      else
        pkgs.pi-coding-agent.override {
          buildNpmPackage =
            recipe:
            pkgs.buildNpmPackage (
              final:
              recipe final
              // {
                version = "1.10.0";
                src = pkgs.fetchFromGitHub {
                  owner = "earendil-works";
                  repo = "pi";
                  tag = "v${final.version}";
                  hash = "sha256-ip/MzyjVi29f2MoYCYYPIN3UpeUmAElD2U7D/h5A6KE=";
                };
                npmDepsHash = "sha256-Y9cQ9Ow4hC/nY7fxpDziEPU3BNVZXsWXYHvYQGI7X30=";
                modelData = pkgs.fetchurl {
                  url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${final.version}.tgz";
                  hash = "sha256-9CBEAIPUAZ6VfrqoytZ9gYc8ZmIy8Ii5vE3UrlWNfBE=";
                };
              }
            );
        };
    # Real file merged with what's there, so Pi can save the chosen model etc.
    mutableSettings = true;
    # Through a fixed path: entries are matched by path, so a store path would
    # leave the old one behind on every bump.
    settings.packages = [ "./local/pi-rex-adapter" ];
  };

  home.file.".pi/agent/local/pi-rex-adapter".source = inputs.pi-rex-adapter;
}
