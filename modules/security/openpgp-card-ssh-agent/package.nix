{
  lib,
  inputs,
  pcsclite,
  pkg-config,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "openpgp-card-ssh-agent";
  version = inputs._meta.openpgp-card-ssh-agent.version;
  src = inputs.openpgp-card-ssh-agent;

  cargoHash = "sha256-7cEVDG5IVysQ0GyMqV7i+BWam2GTrotUpS5MO+wE4iY=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ pcsclite ];

  meta = {
    description = "SSH agent backed by OpenPGP card authentication keys";
    homepage = "https://codeberg.org/openpgp-card/ssh-agent";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "openpgp-card-ssh-agent";
    platforms = lib.platforms.linux;
  };
}
