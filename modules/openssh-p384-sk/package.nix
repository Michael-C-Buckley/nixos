{
  fetchFromGitHub,
  openssh,
}:
let
  upstreamVersion = "10.6p2";
in
(openssh.override { withFIDO = true; }).overrideAttrs (old: {
  pname = "openssh-p384-sk";
  version = "${upstreamVersion}-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "openssh";
    repo = "openssh-portable";
    rev = "0b7ebf7749a68badb2ef4f85ee7d645780d9ef2d";
    hash = "sha256-MjNKISWBNtK32RvRz8M3FFmAZjBdPd1jxyOo9iFPk3Q=";
  };

  # The snapshot already includes this nixpkgs backport.
  patches = builtins.filter (
    patch: (patch.name or "") != "openssh-auth-passwd-include-stdlib.patch"
  ) old.patches;

  # Upstream still uses the release version in the executable banner.
  installCheckPhase = ''
    runHook preInstallCheck
    for binary in ssh sshd; do
      "$out/bin/$binary" -V 2>&1 | grep -F 'OpenSSH_${upstreamVersion},'
    done
    "$out/bin/ssh" -Q key | grep -Fx 'sk-ecdsa-sha2-nistp384@openssh.com'
    runHook postInstallCheck
  '';
})
