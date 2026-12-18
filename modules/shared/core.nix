{ pkgs, config, ... }:

{
  # Rebuild from the flake. On macOS the env is managed by nix-darwin (system +
  # Homebrew + home-manager); elsewhere it's standalone home-manager. nh shows
  # a package diff before switching and asks for sudo itself on darwin.
  programs.zsh.shellAliases.nup =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "git -C ~/nix pull && nh darwin switch ~/nix -H Nikitas-MacBook-Pro"
    else
      "git -C ~/nix pull && nh home switch ~/nix -c ${config.profile.name} -b backup";

  # Auto-accept flake nixConfig (e.g. rmind/rbyte's extra-substituters) so
  # direnv doesn't hang on the interactive accept prompt. Written directly:
  # home-manager's nix.settings would require a `nix.package`, pulling a second
  # nix into the profile — unwanted on these system/determinate-nix hosts.
  # experimental-features etc. live in the system nix.conf, so this is additive.
  home.file.".config/nix/nix.conf".text = ''
    accept-flake-config = true
  '';

  # Silence direnv's per-cd "direnv: loading/export …" chatter. (programs.direnv
  # `silent` is a no-op in this HM version; setting the env var directly works.)
  #
  # Set it in envExtra (.zshenv, runs on every zsh) rather than
  # home.sessionVariables: the latter lives behind hm-session-vars.sh's
  # `__HM_SESS_VARS_SOURCED` once-guard, so a long-running Rex/tmux server
  # started on an older generation exports that flag, and every new pane then
  # short-circuits the guard and never picks up the var. envExtra is
  # unconditional, so new shells get it even inside a stale multiplexer.
  #
  # TZ: on the servers this is standalone home-manager; the system zone belongs
  # to twix (NixOS) or the Ubuntu install — this only covers our own shells and
  # what they launch.
  programs.zsh.envExtra = ''
    export DIRENV_LOG_FORMAT=""
    export TZ="Europe/Berlin"
  '';

  home.packages = [
    pkgs.age
    pkgs.antigravity-cli # `agy`, Google Antigravity's terminal agent
    pkgs.jq
    pkgs.just
    pkgs.ncdu
    pkgs.nh
    pkgs.prek
    pkgs.gdrive3
    pkgs.sops
    pkgs.tealdeer
    (pkgs.callPackage ../../pkgs/verda-cli.nix { })
  ];

  programs = {
    home-manager.enable = true;
    atuin = {
      enable = true;
      settings = {
        auto_sync = false;
        sync_frequency = "5m";
        search_mode = "fuzzy";
        filter_mode = "global";
      };
    };
    btop.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      # Auto-load .envrc under these trusted project roots (no `direnv allow`).
      # Scoped on purpose — don't whitelist all of $HOME.
      config.whitelist.prefix = [
        "${config.home.homeDirectory}/rmind"
        "${config.home.homeDirectory}/rbyte"
      ];
    };
    eza = {
      enable = true;
      git = true;
      icons = "auto";
    };
    fd.enable = true;
    fzf = {
      enable = true;
      # Let Atuin own Ctrl-R; fzf keeps Ctrl-T / Alt-C.
      historyWidget.command = "";
    };
    gh = {
      enable = true;
      # `gh stack`: stacked PRs. Patched (from egorchakov/nix-config) so PR
      # bodies are just the commit body, without the "Stack created with
      # GitHub Stacks CLI" footer.
      extensions = [
        (pkgs.gh-stack.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ../../files/patches/gh-stack-no-footer.patch ];
          # Upstream tests require the attribution footer.
          doCheck = false;
        }))
      ];
    };
    lazygit.enable = true;
    ripgrep.enable = true;
    starship = {
      enable = true;
      settings.format = "$directory$git_branch$git_state$nix_shell$python\n$character";
      settings.right_format = "$username$hostname";
    };
    uv.enable = true;
    yazi = {
      enable = true;
      shellWrapperName = "y";
      settings.mgr = {
        show_symlink = true;
        sort_by = "natural";
        linemode = "size";
      };
      plugins = {
        inherit (pkgs.yaziPlugins) rsync;
      };
      keymap.mgr.prepend_keymap = [
        {
          on = [ "R" ];
          run = "plugin rsync";
          desc = "rsync";
        }
      ];
    };
    zoxide.enable = true;
  };

  # Nothing else prunes this user's profiles: every switch/deploy leaves the
  # previous generation (a few GiB of closure) behind. Weekly, drop generations
  # older than two weeks and collect what that frees. Note the collection is
  # store-wide: it also removes other users' *unrooted* paths on shared boxes.
  services.home-manager.autoExpire = {
    enable = true;
    frequency = "weekly";
    timestamp = "-14 days";
    store = {
      cleanup = true;
      options = "--delete-older-than 14d";
    };
  };

  xdg.configFile."yazi/theme.toml".source = ../../files/yazi-theme.toml;

  # btop writes its own default btop.conf the first time it exits, which would
  # block activation on hosts where it ran before home-manager managed it.
  xdg.configFile."btop/btop.conf".force = true;
}
