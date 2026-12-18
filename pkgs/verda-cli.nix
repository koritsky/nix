{
  lib,
  stdenvNoCC,
  fetchurl,
}:

# Verda Cloud's CLI (`verda`), not in nixpkgs. Upstream's prebuilt release
# binaries; hashes from the release's verda_<version>_SHA256SUMS. `verda update`
# can't replace a store binary: bump the version and hashes here instead.
let
  version = "1.12.1";
  sources = {
    aarch64-darwin = {
      platform = "darwin_arm64";
      hash = "sha256-VTIvy/q9UnxS1ZgIwzvSR5Cu33oC8u97ltLf3MhPm1Q=";
    };
    x86_64-linux = {
      platform = "linux_amd64";
      hash = "sha256-+V65RCHAuHMJY9tlYXJqsGb20yU1VmcegDarbPvEYWc=";
    };
    aarch64-linux = {
      platform = "linux_arm64";
      hash = "sha256-Ymi9roUgEPLH8YqjQ1MFTpx9tiRy4Abs11p/TMOTrdQ=";
    };
  };
  source = sources.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "verda-cli";
  inherit version;

  src = fetchurl {
    url = "https://github.com/verda-cloud/verda-cli/releases/download/v${version}/verda_${version}_${source.platform}.tar.gz";
    inherit (source) hash;
  };
  sourceRoot = ".";

  installPhase = ''
    install -Dm755 verda $out/bin/verda
  '';

  meta = {
    description = "Command-line interface for Verda Cloud";
    homepage = "https://github.com/verda-cloud/verda-cli";
    license = lib.licenses.asl20;
    mainProgram = "verda";
    platforms = lib.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
