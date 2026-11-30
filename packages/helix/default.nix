{
  configPaths,
  steelix,
  symlinkJoin,
  makeBinaryWrapper,
  buildEnv,
  yazi,
  scooter,
  lazygit,
  ...
}:
let
  helixEnv = buildEnv {
    name = "helix-buildenv";
    pathsToLink = [ "/bin" ];
    paths = [
      yazi
      scooter
      lazygit
    ];
  };
in
symlinkJoin {
  name = "hx";
  paths = [ steelix ];
  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    wrapProgram "$out/bin/hx" \
      --prefix PATH : ${helixEnv}/bin \
      --add-flag --config \
      --add-flag ${configPaths.helix + "/config.toml"}
  '';
}
