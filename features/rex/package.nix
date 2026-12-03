# Little Arms: a native Qt/Wayland client for Rex
# I call it `rex` for convenience in my workflow
#
# CLANKED: Opus 5.5 wrote this derivation for me
# libghostty-vt is built from Ghostty's pinned release (with upstream's patches)
# exactly as upstream's build script does, then linked in statically
{
  lib,
  stdenv,
  inputs,
  fetchurl,
  rustPlatform,
  zig_0_17,
  pkg-config,
  qt6,
  fontconfig,
  libnotify,
  libxkbcommon,
  wayland,
}:
let
  version = inputs._meta.little-arms.version;
  vtVersion = "1.0.2";

  src = inputs.little-arms;

  vtSources = {
    src = fetchurl {
      url = "https://release.files.ghostty.org/libghostty-vt/${vtVersion}/libghostty-vt-${vtVersion}.tar.gz";
      hash = "sha256-Hcr6ijNX86a79PJpbmHeYRQAxUaVGHFnk9//018Aiz4=";
    };
    deps = fetchurl {
      url = "https://release.files.ghostty.org/libghostty-vt/${vtVersion}/libghostty-vt-${vtVersion}-deps.tar.gz";
      hash = "sha256-xWFW2+qC/fcfE78NcEzfQ5O2oEII1/lpHg1/YMf5yk0=";
    };
  };

  libghostty-vt = stdenv.mkDerivation {
    pname = "little-arms-libghostty-vt";
    version = vtVersion;
    inherit src;

    nativeBuildInputs = [ zig_0_17 ];
    dontConfigure = true;
    dontInstall = true;
    dontStrip = true;

    buildPhase = ''
      runHook preBuild
      mkdir -p vt-sources
      cp ${vtSources.src} vt-sources/libghostty-vt-${vtVersion}.tar.gz
      cp ${vtSources.deps} vt-sources/libghostty-vt-${vtVersion}-deps.tar.gz
      export ZIG_GLOBAL_CACHE_DIR=$TMPDIR/zig-cache
      export LIBGHOSTTY_VT_SOURCES=$PWD/vt-sources
      patchShebangs scripts
      scripts/build-libghostty-vt.sh $out
      runHook postBuild
    '';
  };

  # cxx-qt resolves every Qt module through qmake, so it needs one merged prefix
  qtBuildEnv = qt6.env "qt6-little-arms" [
    qt6.qtdeclarative
    qt6.qtwayland
    qt6.qtsvg
    qt6.qtshadertools
  ];
in
rustPlatform.buildRustPackage {
  # This is not actually rex, I'm calling it that for my own convenience
  pname = "rex";
  inherit version src;

  # Read from the tack-pinned source so tag bumps need no hash update
  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [
    pkg-config
    qt6.qtbase
    qt6.qtshadertools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    qt6.qtsvg
    fontconfig
    libnotify
    libxkbcommon
    wayland
  ];

  env = {
    LIBGHOSTTY_VT_DIR = libghostty-vt;
    # build.rs emits the static libghostty-vt before cxx-qt's generated archive,
    # which is what references it, so repeat it at the end of the link line
    RUSTFLAGS = "-C link-arg=${libghostty-vt}/lib/libghostty-vt.a";
  };

  # Set here since the Qt setup hook overwrites QMAKE
  preConfigure = ''
    export QMAKE=${qtBuildEnv}/bin/qmake
  '';

  cargoBuildFlags = [
    "-p"
    "little-arms"
  ];
  # The workspace tests need a running Rex server and a display
  doCheck = false;

  postInstall = ''
    install -Dm644 packaging/little-arms.desktop -t $out/share/applications
    install -Dm644 packaging/icons/little-arms.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 LICENSE -t $out/share/licenses/little-arms
    install -Dm644 LICENSES/lucide-ISC.txt LICENSES/feather-MIT.txt -t $out/share/licenses/little-arms
    cp -r ${libghostty-vt}/share/licenses/libghostty-vt $out/share/licenses/little-arms/
  '';

  passthru = { inherit libghostty-vt; };

  meta = {
    description = "Native Linux desktop client for Rex";
    homepage = "https://github.com/ryanrhughes/little-arms";
    license = lib.licenses.mit;
    mainProgram = "little-arms";
    platforms = lib.platforms.linux;
  };
}
