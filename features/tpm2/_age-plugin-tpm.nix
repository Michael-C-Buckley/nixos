# This derivation is a wrapper so that the currently available plugin (1.0.1)
# can work as it previously did as it uses age 1.3.2 and not 1.4, which has
# breaking changes in the current nixpkgs pin that my system has
{
  lib,
  age-plugin-tpm,
  age,
  makeWrapper,
}:

(age-plugin-tpm.override { inherit age; }).overrideAttrs (old: {
  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ makeWrapper ];

  postFixup = (old.postFixup or "") + ''
    wrapProgram "$out/bin/age-plugin-tpm" \
      --prefix PATH : ${lib.makeBinPath [ age ]}

    # age starts the plugin, so TPM encryption must start with the pinned CLI.
    makeWrapper ${lib.getExe age} "$out/bin/age-tpm" \
      --prefix PATH : "$out/bin"
  '';
})
