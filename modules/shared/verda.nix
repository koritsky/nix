{ lib, pkgs, ... }:

# Verda Cloud: the `verda` CLI plus its MCP server for Claude Code and Codex,
# through home-manager's shared MCP list. Both use the CLI's credentials
# (`verda auth login`, ~/.verda/credentials). Tools that create billed
# resources or destroy things refuse to run without an explicit confirm.
let
  verda = pkgs.callPackage ../../pkgs/verda-cli.nix { };
in
{
  home.packages = [ verda ];

  programs.mcp = {
    enable = true;
    servers.verda = {
      command = lib.getExe verda;
      args = [
        "mcp"
        "serve"
      ];
    };
  };
  programs.claude-code.enableMcpIntegration = true;
  programs.codex.enableMcpIntegration = true;
}
