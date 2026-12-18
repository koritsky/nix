{ lib, pkgs, ... }:

let
  version = "0.179.0";
  release =
    {
      aarch64-darwin = {
        target = "aarch64-apple-darwin";
        hash = "f5ddaf7d46079c0129c96a7f338aaa45720dc01ff0c27354c211e7beeecc9333";
      };
      x86_64-darwin = {
        target = "x86_64-apple-darwin";
        hash = "5010d99ff76640592280ef1a9af4b784ea7dd035baddca03894bc32892c03f61";
      };
      aarch64-linux = {
        target = "aarch64-unknown-linux-musl";
        hash = "2e03124a73bd05e332fca1d82beccdcdc05890ec3629fba919aa4044bec7d179";
      };
      x86_64-linux = {
        target = "x86_64-unknown-linux-musl";
        hash = "415bdd1152999b6d54c36986fb8f0b6fcf0ed6dfd1fdeab6f3137273cf1eb3cf";
      };
    }
    .${pkgs.stdenv.hostPlatform.system} or null;
in
{
  programs.codex = {
    enable = true;
    # Keep upstream's matching helpers and resources together.
    package =
      if release == null || lib.versionAtLeast pkgs.codex.version version then
        pkgs.codex
      else
        pkgs.stdenvNoCC.mkDerivation {
          pname = "codex";
          inherit version;
          src = pkgs.fetchurl {
            url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-package-${release.target}.tar.gz";
            sha256 = release.hash;
          };
          sourceRoot = ".";
          dontBuild = true;
          # Preserve the signed macOS executables and bundled library layout.
          dontFixup = true;
          nativeBuildInputs = [ pkgs.installShellFiles ];
          installPhase = ''
            runHook preInstall
            mkdir -p "$out"
            cp -R bin codex-package.json codex-path codex-resources "$out/"
            installShellCompletion --cmd codex \
              --bash <("$out/bin/codex" completion bash) \
              --fish <("$out/bin/codex" completion fish) \
              --zsh <("$out/bin/codex" completion zsh)
            runHook postInstall
          '';
        };
    # Write config.toml as a real file (merged with what's there) instead of a
    # read-only store symlink, so Codex can persist "trust this folder?" etc.
    mutableSettings = true;
    settings = {
      personality = "pragmatic";
      approval_policy = "never";
      sandbox_mode = "danger-full-access";
      web_search = "live";
      suppress_unstable_features_warning = true;
      tui = {
        theme = "dracula";
        status_line = [
          "model-with-reasoning"
          "context-remaining"
          "current-dir"
          "git-branch"
          "five-hour-limit"
          "weekly-limit"
          "context-window-size"
          "used-tokens"
        ];
      };
      features = {
        daemon_auto_start = false;
        apply_patch_freeform = true;
        fast_mode = true;
        multi_agent = true;
        remote_models = true;
        runtime_metrics = true;
        shell_snapshot = true;
        unified_exec = true;
        goals = true;
        hooks = true;
        memories = true;
        undo = true;
      };
    };
  };
}
