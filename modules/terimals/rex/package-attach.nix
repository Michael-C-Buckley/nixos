# Installs the official prebuilt rex-attach release instead of building from
# source.
#
# The Linux release binaries are statically linked against musl: they have no
# ELF interpreter and no shared-library dependencies, so they run on NixOS
# unmodified and there is nothing for patchelf to rewrite. The install check
# runs the binary inside the build sandbox, which has no /lib or system loader;
# a future dynamically linked release would fail there instead of installing a
# broken binary.
#
# Use from a NixOS configuration:
#
#   environment.systemPackages = [ pkgs.localRexAttach ];
#
# To update, set `version` and replace each hash with the output of:
#
#   nix store prefetch-file --json \
#     https://github.com/nivox/rex-attach/releases/download/v<version>/rex-attach-<target>.tar.gz
{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
}:
let
  version = "0.1.7";
  releases = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-oWp3NC3ucMKz4+S/+wvOx6XXFjMQgukjJyR7vjUXsNo=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-td2izS/mW5nr6DrwiMhIyzCDYzzH3YWCigGA3wH+UpA=";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      hash = "sha256-q0imcJV8lFaXVGHJZXBl99IEHXyc8WwR3Eco3kQd4yY=";
    };
  };
  inherit (stdenvNoCC.hostPlatform) system;
  release = releases.${system} or (throw "rex-attach-bin: no prebuilt release for ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "rex-attach-bin";
  inherit version;

  src = fetchurl {
    url = "https://github.com/nivox/rex-attach/releases/download/v${version}/rex-attach-${release.target}.tar.gz";
    inherit (release) hash;
  };

  # Install the upstream binary byte-for-byte. Stripping would also invalidate
  # the ad-hoc code signature that macOS requires on Apple Silicon.
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 rex-attach "$out/bin/rex-attach"
    install -Dm644 -t "$out/share/doc/rex-attach" README.md THIRD_PARTY.md config.example.json
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  meta = {
    description = "Unix terminal client for existing terminal blocks on a local Rex server (official prebuilt release)";
    homepage = "https://github.com/nivox/rex-attach";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "rex-attach";
    platforms = builtins.attrNames releases;
  };
}
