# Overlay for the local derivations
# See the ./_age-plugin-tpm.nix for more info
final: prev: {
  rex-attach = final.localRexAttach;
  age-1_3_2 = final.callPackage ./_age-1_3_2.nix { };
  age-plugin-tpm =
    if final.lib.meta.availableOn prev.stdenv.hostPlatform final.age-1_3_2 then
      final.callPackage ./_age-plugin-tpm.nix {
        inherit (prev) age-plugin-tpm;
        age = final.age-1_3_2;
      }
    else
      prev.age-plugin-tpm;
}
