{
  lib,
  pkgs,
  git,
  neovim,
  localComview,
  localGitCredentialSops,
  settings ? { },
}:
let
  escapeValue =
    value:
    lib.escapeShellArg (
      if builtins.isPath value then "${value}" else lib.generators.mkValueStringDefault { } value
    );
  applySetting =
    key: value:
    let
      name = lib.escapeShellArg key;
      values = if value == null then [ ] else value;
    in
    if value == null || builtins.isList value then
      ''
        git config --file "$out/defaults" --unset-all -- ${name} || [ "$?" -eq 5 ]
        ${lib.concatMapStringsSep "\n" (entry: ''
          git config --file "$out/defaults" --add -- ${name} ${escapeValue entry}
        '') values}
      ''
    else
      ''
        git config --file "$out/defaults" --replace-all -- ${name} ${escapeValue value}
      '';

  config = pkgs.runCommand "git-config" { nativeBuildInputs = [ git ]; } ''
    # Flatten the shared defaults so overrides can also remove shared keys.
    mkdir -p "$out"
    cat ${./config/common.inc} ${./config/config} > "$out/defaults"
    git config --file "$out/defaults" --unset-all include.path
    ${applySetting "core.excludesfile" ./config/ignore}
    ${lib.concatStrings (lib.mapAttrsToList applySetting settings)}

    # Keep Git's platform system config ahead of the package defaults.
    git config --file "$out/gitconfig" --add include.path "$(git var GIT_CONFIG_SYSTEM)"
    git config --file "$out/gitconfig" --add include.path defaults
  '';
in
pkgs.symlinkJoin {
  pname = "git";
  inherit (git) version;
  paths = [ git ];
  nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
  postBuild = ''
    wrapProgram "$out/bin/git" \
      --set-default GIT_CONFIG_SYSTEM ${config}/gitconfig \
      --suffix PATH : ${
        lib.makeBinPath [
          localComview
          neovim
          localGitCredentialSops
        ]
      }
  '';
  meta.mainProgram = "git";
}
