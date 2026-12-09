{ config, lib, ... }:

# Fleet SSH key: lets the servers ssh to each other on their own, so agents on
# one box can reach another without the Mac's forwarded agent (which goes stale
# whenever the Mac sleeps or Rex restarts). Create or rotate it with
# scripts/fleet-key-rotate.sh.
#
# - Private half: fleet-secrets.yaml (sops, servers' age key) -> ~/.ssh/id_fleet,
#   only on hosts with profile.fleetKey (they need the age key).
# - Public half: appended to ~/.ssh/authorized_keys on every server, limited to
#   the fleet's subnets. That file, not /etc/ssh/authorized_keys.d (twix's), so
#   twix deploys leave it alone; only the fleet line is touched, other keys stay.
let
  pub = lib.fileContents ../files/fleet-key.pub;
  comment = "fleet@nikita-servers";
  line = ''from="192.168.207.0/24,172.30.0.0/24" ${pub}'';
  home = config.home.homeDirectory;
in
{
  sops = lib.mkIf config.profile.fleetKey {
    age.keyFile = "${home}/.config/sops/age/keys.txt";
    secrets.fleet-ssh-key = {
      sopsFile = ../fleet-secrets.yaml;
      path = "${home}/.ssh/id_fleet";
      mode = "0600";
    };
  };

  programs.ssh.settings = lib.mkIf config.profile.fleetKey (
    # Same "name IP" patterns as modules/linux.nix, so ssh by IP uses the key too.
    lib.mapAttrs' (
      name: ip: lib.nameValuePair "${name} ${ip}" { IdentityFile = "~/.ssh/id_fleet"; }
    ) (import ../lib/ssh-hosts.nix)
  );

  # Replace any older fleet line (rotation) and add the current one.
  home.activation.fleetAuthorizedKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ak="${home}/.ssh/authorized_keys"
    line=${lib.escapeShellArg line}
    if ! grep -qxF -- "$line" "$ak" 2>/dev/null; then
      run install -d -m 700 "${home}/.ssh"
      if [ -f "$ak" ]; then
        run sed -i '/ ${comment}$/d' "$ak"
      fi
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '%s\n' "$line" >>"$ak"
        chmod 600 "$ak"
      fi
      verboseEcho "Added the fleet key to $ak"
    fi
  '';
}
