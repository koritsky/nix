{ lib, pkgs, ... }:

let
  version = "0.178.0";
  release =
    {
      aarch64-darwin = {
        target = "aarch64-apple-darwin";
        hash = "a039520624ee9051173c11d88c46a3623d8820e17315176586573b2d3b651f8a";
      };
      x86_64-darwin = {
        target = "x86_64-apple-darwin";
        hash = "6350e06b4d66e6a93bd88eb47db88a8f2081a325a67d3a76763513c8431d1870";
      };
      aarch64-linux = {
        target = "aarch64-unknown-linux-musl";
        hash = "bff839b7a3e92e73b3258f3edf5c518ce2c14d25541430f1e74f8bbb2fcaeb5c";
      };
      x86_64-linux = {
        target = "x86_64-unknown-linux-musl";
        hash = "493626d618ba486c9322d273f475d28ab55d45301c4827f148b702a39377a84d";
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
