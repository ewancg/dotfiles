{ config
, lib
, pkgs
, util
, ...
}:
let
  col = config.lib.stylix.colors;
  dummy = "255,0,128";
  h2d = util.style.hexColorToDecimalTriplet;
  standard_dialogs = "XDG Desktop Portal";
  icon_theme = "Arc-dark";
  carbon-palette = {
    window = "3c3d40";
    base = "2e2f31";
    alternateBase = "29292b";
    button = "4a4b50";

    windowText = "d0d1d4";
    text = "d0d1d4";

    buttonText = "d0d1d4";
    accent = "a0d39d";
    highlight = "a0d39d";
    highlightedText = "2d2c27";
    tooltipBase = "3c3d40";
    tooltipText = "d0d1d4";
    brightText = "f0f0f0";
    link = "a0d39d";
    linkVisited = "459141";
    placeholderText = "898a8c";

    disabledButton = "45464b";
    disabledText = "898a8c";
    disabledIcon = "898a8c";

    light = "5a5b60"; # Qt5 default (gray)
    midlight = "4f5055"; # Qt5 default (gray) – normal border
    dark = "47484d"; # pressed background darkening
    mid = "4a4b50";
    shadow = "3c3d40";
  };

  qt5 = {
    carbon-colors = with carbon-palette; pkgs.writeText "carbon-qt5.conf" ''
      [ColorScheme]
      active_colors=#ff${windowText},#ff${button},#ff${light},#ff${midlight},#ff${dark},#ff${mid},#ff${text},#ff${brightText},#ff${buttonText},#ff${base},#ff${window},#ff${shadow},#66${highlight},#ff${highlightedText},#ff${link},#cc${linkVisited},#ff${alternateBase},#ff${base},#ff${tooltipBase},#ff${tooltipText},#ff${placeholderText}
      disabled_colors=#cd${disabledText},#cd${disabledButton},#cd${light},#cd${midlight},#cd${dark},#cd${mid},#cd${disabledText},#cd${brightText},#cd${disabledText},#cd${base},#cd${window},#cd${shadow},#33${midlight},#cd${highlightedText},#cd${link},#aa${linkVisited},#cd${alternateBase},#cd${base},#cd${tooltipBase},#cd${tooltipText},#cd${placeholderText}
      inactive_colors=#ff${windowText},#ff${button},#ff${light},#ff${midlight},#ff${dark},#ff${mid},#ff${text},#ff${brightText},#ff${buttonText},#ff${base},#ff${window},#ff${shadow},#66${midlight},#ff${highlightedText},#ff${link},#cc${linkVisited},#ff${alternateBase},#ff${base},#ff${tooltipBase},#ff${tooltipText},#ff${placeholderText}
    '';
    carbon-conf = ''
      [Appearance]
      color_scheme_path=${qt5.carbon-colors}
      custom_palette=true
      icon_theme=${icon_theme}
      standard_dialogs="${standard_dialogs}"
      style=phantom
    '';
  };
  qt6 = {
    carbon-colors = with carbon-palette; pkgs.writeText "carbon-qt6.conf" ''
      [ColorScheme]
      active_colors=#ff${windowText},#ff${button},#ff${accent},#ff${dark},#ff${dark},#ff${mid},#ff${text},#ff${brightText},#ff${buttonText},#ff${base},#ff${window},#ff${shadow},#44${highlight},#ff${highlightedText},#ff${link},#cc${linkVisited},#ff${alternateBase},#ff${base},#ff${tooltipBase},#ff${tooltipText},#ff${placeholderText},#44${accent}
      disabled_colors=#cd${disabledText},#cd${disabledButton},#cd${light},#cd${dark},#cd${dark},#cd${mid},#cd${disabledText},#cd${brightText},#cd${disabledText},#cd${base},#cd${window},#cd${shadow},#33${midlight},#cd${highlightedText},#cd${link},#aa${linkVisited},#cd${alternateBase},#cd${base},#cd${tooltipBase},#cd${tooltipText},#cd${placeholderText},#33${midlight}
      inactive_colors=#ff${windowText},#ff${button},#ff${light},#ff${dark},#ff${dark},#ff${mid},#ff${text},#ff${brightText},#ff${buttonText},#ff${base},#ff${window},#ff${shadow},#44${shadow},#ff${highlightedText},#ff${link},#cc${linkVisited},#ff${alternateBase},#ff${base},#ff${tooltipBase},#ff${tooltipText},#ff${placeholderText},#44${midlight}
    '';
    carbon-conf = ''
      [Appearance]
      color_scheme_path=${qt6.carbon-colors}
      custom_palette=true
      icon_theme=${icon_theme}
      standard_dialogs="${standard_dialogs}"
      style=phantom
    '';
  };
in
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = lib.mkForce "prefer-dark";

  };

  home = {
    packages = with pkgs; [
      #darkly-qt5
      #darkly

      (pkgs.libsForQt5.callPackage ../misc/phantom-style/default.nix { })
      (pkgs.callPackage ../misc/phantom-style/default6.nix { })

      libsForQt5.qt5ct
      qt6Packages.qt6ct
      # (qt6Packages.qt6ct.overrideAttrs (prev: {
      #   patches = prev.patches or [ ] ++ [ ../misc/qt6ct-patch/patch ];
      #   buildInputs =
      #     prev.buildInputs or [ ]
      #     ++ (with kdePackages; [
      #       kconfig
      #       kcolorscheme
      #       kiconthemes
      #       qqc2-desktop-style
      #     ]);
      # }))
      arc-icon-theme
    ];
    sessionVariables = {
      QT_QPA_PLATFORMTHEME = "qt6ct";
      QT_SCALE_FACTOR_ROUNDING_POLICY = "Ceil";
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "Ayu";
      package = pkgs.ayu-theme-gtk;
    };
    # Preexisting behavior (home.stateVersion predates the default flip):
    # GTK4 apps should pick up the same theme as GTK3 rather than the new
    # upstream default of none.
    gtk4.theme = config.gtk.theme;
    colorScheme = lib.mkForce "dark";
    cursorTheme = lib.mkForce {
      name = "Arc";
      package = pkgs.arc-icon-theme;
    };
    iconTheme = lib.mkForce {
      name = "Arc";
      package = pkgs.arc-icon-theme;
    };
    font = lib.mkForce {
      name = "San Francisco Text";
    };
  };

  xdg.configFile."qt5ct/qt5ct.conf".text = qt5.carbon-conf;
  xdg.configFile."qt6ct/qt6ct.conf".text = qt6.carbon-conf;

  xdg.configFile."kdeglobals".text = ''
    [ColorEffects:Disabled]
    Color=${h2d col.base00}
    ColorAmount=0.5
    ColorEffect=3
    ContrastAmount=0.5
    ContrastEffect=0
    IntensityAmount=0
    IntensityEffect=0

    [ColorEffects:Inactive]
    ChangeSelectionColor=true
    Color=${h2d col.base01}
    ColorAmount=0.4
    ColorEffect=3
    ContrastAmount=0.4
    ContrastEffect=0
    Enable=true
    IntensityAmount=-0.2
    IntensityEffect=0

    [Colors:Button]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${dummy}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${dummy}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${dummy}
    ForegroundPositive=${dummy}
    ForegroundVisited=${h2d col.base0E}

    [Colors:Complementary]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${h2d col.base0E}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${dummy}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${dummy}
    ForegroundPositive=${dummy}
    ForegroundVisited=${h2d col.base0E}

    [Colors:Selection]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${h2d col.base0D}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${h2d col.base05}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${h2d col.base00}
    ForegroundPositive=${dummy}
    ForegroundVisited=${h2d col.base0E}

    [Colors:Tooltip]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${dummy}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${dummy}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${dummy}
    ForegroundPositive=${dummy}
    ForegroundVisited=${h2d col.base0E}

    [Colors:View]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${h2d col.base00}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${dummy}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${dummy}
    ForegroundPositive=${dummy}
    ForegroundVisited=${h2d col.base0E}

    [Colors:Window]
    BackgroundAlternate=${dummy}
    BackgroundNormal=${h2d col.base01}
    DecorationFocus=${h2d col.base0D}
    DecorationHover=${h2d col.base0D}
    ForegroundActive=${dummy}
    ForegroundInactive=${dummy}
    ForegroundLink=${dummy}
    ForegroundNegative=${dummy}
    ForegroundNeutral=${dummy}
    ForegroundNormal=${h2d col.base06}
    ForegroundPositive=${h2d col.base06}
    ForegroundVisited=${h2d col.base0E}

    [General]
    ColorScheme=stylix
    Name=stylix
    shadeSortColumn=true

    [KDE]
    contrast=0

    [WM]
    activeBackground=${h2d col.base02}
    activeBlend=${h2d col.base07}
    activeForeground=${h2d col.base06}
    inactiveBackground=${h2d col.base01}
    inactiveBlend=${h2d col.base04}
    inactiveForeground=${h2d col.base05}
  '';
}
