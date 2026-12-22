# JUPITER (JSC) login node; the importing module adds IdentityFile. JSC wants
# TOTP on every new connection, so share one: `ssh -fN jupiter`.
{
  HostName = "login.jupiter.fz-juelich.de";
  User = "koritskii1";
  AddressFamily = "inet";
  IdentitiesOnly = true;
  ControlMaster = "auto";
  ControlPath = "~/.ssh/cm/%r@%h:%p";
  ControlPersist = "24h";
  ServerAliveInterval = 60;
  ServerAliveCountMax = 3;
}
