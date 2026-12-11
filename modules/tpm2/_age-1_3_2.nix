# See the ./_age-plugin-tpm.nix for more info
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  # I normally tack releases, but these are specific to 1.3.2
  # which means a simple fetchurl is appropriate
  releases = {
    x86_64-linux = {
      target = "linux-amd64";
      sha256 = "cbe24006683f8eb669266162894b9a522a1af52f2665fbc63a4bb032ed26ac10";
    };
    aarch64-linux = {
      target = "linux-arm64";
      sha256 = "6b8dc4333c53a5a57c9e5834e3a48f92605d7154014cd07269ff3327db5d37f4";
    };
    aarch64-darwin = {
      target = "darwin-arm64";
      sha256 = "e2020b073c44f692685a24d6abc378817eb81ffaaf49fd0531ef8565f767f2f5";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "age";
  version = "1.3.2";

  src = fetchurl {
    url = "https://github.com/FiloSottile/age/releases/download/v${finalAttrs.version}/age-v${finalAttrs.version}-${release.target}.tar.gz";
    inherit (release) sha256;
  };

  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t "$out/bin" age age-keygen age-inspect
    install -Dm644 LICENSE "$out/share/licenses/age/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "age 1.3.2 from the upstream binary release";
    homepage = "https://age-encryption.org/";
    license = lib.licenses.bsd3;
    mainProgram = "age";
    platforms = builtins.attrNames releases;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
