{ lib
, mkDerivation
, fetchFromGitHub
, qmake
, qtbase
}:

mkDerivation rec {
  pname = "phantomstyle";
  version = "unstable-2021-05-24";

  src = fetchFromGitHub {
    owner = "randrew";
    repo = "phantomstyle";
    rev = "309c97a955f6cdfb1987d1dd04c34d667e4bfce1";
    hash = "sha256-q75NJlS4bGuGLRzyhY326YxPq7ErJHIyS0MXiDEx3o0=";
  };

  # The plugin is built from the dedicated qmake project (no CMakeLists.txt present)
  sourceRoot = "source/src/styleplugin";

  # Only qmake is needed; the .pro pulls in everything from ../phantom/phantom.pri
  nativeBuildInputs = [ qmake ];

  # qtbase provides Qt::Widgets (and the qtPluginPrefix attribute used below)
  buildInputs = [ qtbase ];

  # The phantomstyleplugin.pro has no `target.path` / `INSTALLS` rules,
  # so `make install` does nothing. We place the plugin exactly where
  # Qt expects style plugins (mirroring Breeze, adwaita-qt, qtstyleplugins, etc.).
  # The built artifact is `libphantomstyleplugin.so` (TEMPLATE = lib on Unix).
  postInstall = ''
    mkdir -p $out/${qtbase.qtPluginPrefix}/styles
    cp -v libphantomstyleplugin.so $out/${qtbase.qtPluginPrefix}/styles/
  '';

  meta = with lib; {
    description = "Cross-platform QStyle for traditionalists (as a QStylePlugin)";
    longDescription = ''
      Phantom is a complete rewrite of QFusionStyle with many fixes and
      improvements. It is built here exactly like a Qt style plugin
      (phantomstyleplugin.so with JSON metadata registering the "phantom" style).
      Use via `QApplication::setStyle("phantom")` or by installing the package
      into a Qt environment (libsForQt5.phantomstyle or similar).
    '';
    homepage = "https://github.com/randrew/phantomstyle";
    license = licenses.lgpl21Only;
    maintainers = with maintainers; [ /* your name here */ ];
    platforms = platforms.unix;
  };
}
