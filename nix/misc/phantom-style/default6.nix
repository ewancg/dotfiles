{ lib
, stdenv
, qt6
, fetchFromGitHub
}:

stdenv.mkDerivation rec {
  pname = "phantomstyle-qt6";
  version = "unstable-2024-07-23";

  src = fetchFromGitHub {
    owner = "jcelerier";
    repo = "phantomstyle";
    rev = "509868360ffbf2b3e756f66c5c8a9e9011d87595";
    hash = "sha256-7oKSHadVDwynn+WhQY6YimUt530GBJUQETR2aK22zYo=";
  };

  sourceRoot = "source/src/styleplugin";

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [ qt6.qtbase ];

  # This single line stops the upstream warnings from being treated as errors
  NIX_CFLAGS_COMPILE = "-Wno-error";

  # Your exact last working postPatch — untouched
  postPatch = ''
    echo "→ Applying PhantomStyle Qt6 fixes (button text + hover + combobox borders)"

    # 1. Button text: ALWAYS white (QPalette::ButtonText), never accent on press
    substituteInPlace ../phantom/phantomstyle.cpp \
      --replace 'isSunken ? QPalette::Light : QPalette::ButtonText' \
                'QPalette::ButtonText'

    # 2. Button border: normal = dark gray, hover = green, pressed = green + dark bg
    substituteInPlace ../phantom/phantomstyle.cpp \
      --replace 'hover            ? S_frame_outline_base' \
                'hover            ? S_frame_outline'

    # 3. Combobox / lineedit / all controls: always consistent dark border (like Qt5)
    substituteInPlace ../phantom/phantomstyle.cpp \
      --replace 'hasFocus  ? S_frame_outline' \
                'hasFocus  ? S_frame_outline : S_frame_outline_base'
  '';

  postInstall = ''
    mkdir -p $out/${qt6.qtbase.qtPluginPrefix}/styles
    cp -v libphantomstyleplugin.so $out/${qt6.qtbase.qtPluginPrefix}/styles/
  '';

  meta = with lib; {
    description = "PhantomStyle Qt6 with button text + hover fixes";
    homepage = "https://github.com/jcelerier/phantomstyle";
    license = licenses.lgpl21Only;
    platforms = platforms.unix;
  };
}
