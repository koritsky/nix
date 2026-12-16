{
  description = "Shared CLI environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # Homebrew tap for Clawdboard (menu bar monitor for Claude Code sessions).
    homebrew-clawdboard = {
      url = "github:apocohq/homebrew-clawdboard";
      flake = false;
    };
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    deploy-rs.url = "github:serokell/deploy-rs";
    deploy-rs.inputs.nixpkgs.follows = "nixpkgs";
    # Fleet GPU dashboard + Slack alerting (private repo; SSH so it auths with
    # the local key — github: would need a token).
    updog.url = "git+ssh://git@github.com/yaak-ai/updog?ref=main";
    updog.inputs.nixpkgs.follows = "nixpkgs";
    # Prebuilt Rex + its home-manager module (services.rex runs the server on the
    # Linux hosts, reachable over Rex's built-in Tailscale). Public stable
    # channel; flake.lock pins the exact release.
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    # Agent skills (modules/shared/agent-skills.nix): the module plus skill
    # sources, none of them flakes. yaak-stack is private, hence SSH.
    agent-skills.url = "github:Kyure-A/agent-skills-nix";
    agent-skills.inputs.nixpkgs.follows = "nixpkgs";
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    rerun-skills = {
      url = "github:rerun-io/rerun";
      flake = false;
    };
    rust-skills = {
      url = "github:actionbook/rust-skills";
      flake = false;
    };
    copper-rs-skills = {
      url = "github:copper-project/copper-rs-skills";
      flake = false;
    };
    yaak-stack = {
      url = "git+ssh://git@github.com/yaak-ai/stack?ref=main";
      flake = false;
    };

    # Pi extension (modules/shared/pi.nix). Third-party code running with full
    # permissions, so pinned to a release: read the diff before bumping the tag.
    pi-rex-adapter = {
      url = "github:xiangsam/pi-rex-adapter/v0.1.15";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      nix-homebrew,
      homebrew-clawdboard,
      sops-nix,
      stylix,
      deploy-rs,
      updog,
      rex,
      ...
    }:
    let
      # Home-manager modules common to every host (standalone or via nix-darwin).
      sharedHomeModules = [
        sops-nix.homeManagerModules.sops
        stylix.homeModules.stylix
        inputs.agent-skills.homeManagerModules.default
        { home.stateVersion = "26.05"; }
        # Stylix master still declares 26.11 while nixpkgs/home-manager are on
        # 27.05; drop this once stylix/stylix/release.nix moves to 27.05.
        { stylix.enableReleaseChecks = false; }
      ];

      # deploy-rs's activate binary is a cache miss for us: deploy-rs.inputs.nixpkgs
      # follows ours, so their prebuilt binary doesn't match and every host
      # compiles deploy-rs + ~60 crates from source (~4 min each). nixpkgs' own
      # deploy-rs IS cached, so swap the binary in and keep deploy-rs's activation
      # lib (upstream's documented `deployPkgs` pattern). The lib references
      # `final.deploy-rs.deploy-rs`, hence the overlay fix-point rather than a
      # plain attrset.
      deployLib = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system:
        (import nixpkgs {
          inherit system;
          overlays = [
            deploy-rs.overlays.default
            (_: prev: {
              deploy-rs = prev.deploy-rs // {
                inherit (nixpkgs.legacyPackages.${system}) deploy-rs;
              };
            })
          ];
        }).deploy-rs.lib
      );

      mkHome =
        system: hostModule:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          # mkHome only builds the Linux servers; the Mac runs the Rex app.
          modules = sharedHomeModules ++ [
            rex.homeManagerModules.default
            hostModule
          ];
        };

      # x86_64 GPU boxes. Each gets its own homeConfiguration (same
      # server-linux.nix) so its Rex Tailscale node gets a unique name.
      fleet = [
        "kitkat"
        "sisyphos"
        "berghain"
        "tresor"
        "aboutblank"
      ];

      # Shared config for the aarch64 delta boxes (delta-devkit/delta-devcar).
      mkDelta =
        name:
        mkHome "aarch64-linux" {
          imports = [ ./hosts/server-linux.nix ];
          profile.name = name;
          profile.secrets = false;
        };

      # system defaults to x86_64-linux (the bulk of the fleet); pass
      # aarch64-linux for ARM boxes (the delta boxes).
      mkEnvNode =
        {
          host,
          hmConfig,
          system ? "x86_64-linux",
        }:
        {
          hostname = host;
          sshUser = "nikita";
          profiles.home = {
            user = "nikita";
            path = deployLib.${system}.activate.home-manager hmConfig;
            remoteBuild = true;
            magicRollback = false;
          };
        };
    in
    {
      # Tools used by the justfile, taken from our locked nixpkgs because they are
      # cached there. `github:serokell/deploy-rs#default` is a cache miss on both
      # cache.nixos.org and deploy-rs.cachix.org, so `nix run`ing it compiled the
      # CLI from source here on every deploy; this also keeps the CLI in lockstep
      # with the activate binary that `deployLib` bakes into each profile.
      packages.aarch64-darwin = {
        inherit (nixpkgs.legacyPackages.aarch64-darwin) deploy-rs nix-output-monitor;
      };

      # `nix fmt`: nixfmt over the whole tree.
      formatter = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" "aarch64-linux" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );

      # macOS machine — system + Homebrew + both users' home-manager, applied
      # with `sudo darwin-rebuild switch --flake ~/nix#Nikitas-MacBook-Pro`.
      darwinConfigurations."Nikitas-MacBook-Pro" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        modules = [
          ./modules/darwin-system.nix
          nix-homebrew.darwinModules.nix-homebrew
          {
            nix-homebrew = {
              enable = true;
              user = "kortisky"; # current owner of /opt/homebrew
              autoMigrate = true; # adopt the existing brew install
              # Third-party taps come from Nix: `brew tap` can't clone them from
              # this account, because Library/Taps belongs to the owner above.
              # Activation copies each one into place; the casks themselves are
              # listed in modules/darwin-system.nix.
              taps."apocohq/homebrew-clawdboard" = homebrew-clawdboard;
            };
          }
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "pre-darwin"; # fresh ext: avoid colliding with stale *.hm-bak
            home-manager.sharedModules = sharedHomeModules;
            # Servers that get the Mac's SSH agent in Rex (modules/darwin-rex.nix),
            # as host -> login user.
            home-manager.extraSpecialArgs.inputs = inputs;
            home-manager.extraSpecialArgs.rexHosts =
              nixpkgs.lib.genAttrs (fleet ++ [ "renate" ]) (_: "nikita")
              // {
                kit-thinkpad = "kit";
              };
            home-manager.users.nikitaak = import ./hosts/nikitaak.nix;
            home-manager.users.kortisky = import ./hosts/kortisky.nix;
          }
        ];
      };

      homeConfigurations = {
        server-linux = mkHome "x86_64-linux" ./hosts/server-linux.nix;
        # Ubuntu laptop, updated locally with `nup` (not in deploy.nodes).
        kit-thinkpad = mkHome "x86_64-linux" ./hosts/kit-thinkpad.nix;
        # aarch64 delta boxes (Yaak Embedded OS, Determinate Nix). Secrets off
        # until the age key is on the box — flip profile.secrets once
        # ~/.config/sops/age/keys.txt exists.
        delta-devkit = mkDelta "delta-devkit";
        delta-devcar = mkDelta "delta-devcar";
        renate = mkHome "x86_64-linux" {
          imports = [
            ./hosts/server-linux.nix
            updog.homeModules.default
          ];
          profile.name = "renate";
          profile.secrets = false;
          profile.fleetKey = true; # age key is on renate now
          services.updog.enable = true;
          # alerts v2 on trial in ml-updog-v2 (main: C07U0RHPM17, ml-up-dog);
          # names in plain text there, so no one is pulled into the channel
          services.updog.slackChannel = "C0CM9K6C86Q"; # ml-updog-v2
          services.updog.slackMention = false;
          services.updog.slackOncall = [ "U06NKNZNB4H" ]; # nikita
          services.updog.slackUsers = {
            alex = "U0B32P3K2DA";
            dmitry = "U0BLHVBMDQE";
            evgenii = "U03PKBEULRF";
            harsimrat = "UPVQNRPN0";
            max = "U0B1U5CN2NM";
            nikita = "U06NKNZNB4H";
            parsa = "U0AC60ZS44B";
            rune = "U0AQRMLEM5W";
          };
          # twix hosts with updog's collector (yaak-ai/twix#7): reached as the
          # restricted `updog` user; berghain isn't in twix yet, so it stays on nikita
          services.updog.collectorHosts = [
            "aboutblank"
            "kitkat"
            "renate"
            "sisyphos"
            "tresor"
            "delta-devkit"
            "delta-devcar"
          ];
        };
      }
      // nixpkgs.lib.genAttrs fleet (
        host:
        mkHome "x86_64-linux" {
          imports = [ ./hosts/server-linux.nix ];
          profile.name = host;
        }
      );

      deploy.nodes =
        nixpkgs.lib.genAttrs fleet (
          host:
          mkEnvNode {
            inherit host;
            hmConfig = self.homeConfigurations.${host};
          }
        )
        // {
          renate = mkEnvNode {
            host = "renate";
            hmConfig = self.homeConfigurations.renate;
          };
        }
        // nixpkgs.lib.genAttrs [ "delta-devkit" "delta-devcar" ] (
          host:
          mkEnvNode {
            inherit host;
            system = "aarch64-linux";
            hmConfig = self.homeConfigurations.${host};
          }
        );
    };
}
