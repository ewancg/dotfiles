{ config
, lib
, pkgs
, util
, ...
}:
let
  col = config.lib.stylix.colors;
  mediaDir = "${config.home.homeDirectory}/media";
  
  samsungLF32TU87 = {
    desc = "Samsung Electric Company LF32TU87 HCPRA08903";
    mode = "903.40 3840 4168 4592 5344 2160 2161 2164 2254 +hsync -vsync";
    pos = "0x0";
    scale = "1.33";
    bitdepth = 8;
  };

  xymMNN = {
    desc = "XYM MNN 0x00000055";
    mode = "921.87 2560 2792 3080 3600 1600 1601 1604 1742 +hsync -vsync";
    pos = "auto-center-down";
    scale = "1.67";
    bitdepth = 10;
  };

  acerB326HK = {
    desc = "Acer Technologies B326HK T1NAA0038522";
    mode = "903.40 3840 4168 4592 5344 2160 2161 2164 2254 -hsync -vsync";
    pos = "auto-right";
    scale = "1.33";
    bitdepth = 8;
  };

  m1 = samsungLF32TU87;
  m2 = xymMNN;
  m3 = acerB326HK;

  # Variables natively handled by Nix
  mod = "SUPER";
  terminal = "${pkgs.alacritty}/bin/alacritty";
  fileManager = "nautilus";
  fileSearch = "fsearch";
  menu = "wofi --show drun --hide-scroll true --width 640 --height 360 --allow-images true";

  # Lua translation helpers
  lua = lib.generators.mkLuaInline;

  mkBind = key: action: {
    _args = [ key (lua action) ];
  };

  mkBindFlag = key: action: flags: {
    _args = [ key (lua action) flags ];
  };
in
{
  home.sessionVariables = {
    # XWayland scaling is disabled
    XCURSOR_SIZE = "24";
    HYPRCURSOR_SIZE = "24";
    #HYPRCURSOR_SIZE = "192";

    # Wayland
    SDL_VIDEODRIVER = "wayland,x11,windows";
    SDL2_VIDEO_DRIVER = "wayland,x11,windows";
    GDK_BACKEND = "wayland,x11,*";

    CLUTTER_BACKEND = "wayland";

    QT_AUTO_SCREEN_SCALE_FACTOR = 1;
    QT_QPA_PLATFORM = "wayland;xcb";

    MOZ_ENABLE_WAYLAND = 1;
    _JAVA_AWT_WM_NONREPARENTING = 1;

    __GL_MaxFramesAllowed = 0;

    # Wayland
    XDG_SESSION_TYPE = "wayland";
    # https://www.reddit.com/r/linux_gaming/comments/1cvrvyg/psa_easy_anticheat_eac_failed_to_initialize/

    NIXOS_OZONE_WL = "1";

    # Hyprland
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";

    # Qt
    QT_WAYLAND_DISABLE_WINDOWDECORATION = 1;
    # QT_QPA_PLATFORMTHEME = "qt5ct";
    # QT_STYLE_OVERRIDE = "qt5ct-style";

    # No GTK_THEME override here - it takes precedence over gtk-3.0/settings.ini
    # and was masking the dark "Ayu" theme + prefer-dark-theme that
    # home-manager (via qpalette.nix, gtk.theme/colorScheme) already generates.
  };

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    
    settings = {
      # ---------------------------------------------------------
      # CORE CONFIGURATION 
      # Generates hl.config({...}) 
      # ---------------------------------------------------------
      config = {
        xwayland.force_zero_scaling = true;
        cursor.no_hardware_cursors = false;

        general = {
          gaps_in = 2;
          gaps_out = 4;
          border_size = 2;
          "col.active_border" = "rgb(${col.base0D})";
          "col.inactive_border" = "rgb(${col.base02})";
          "col.nogroup_border" = "rgb(${col.base02})";
          "col.nogroup_border_active" = "rgb(${col.base04})";
          resize_on_border = true;
          allow_tearing = true;
          layout = "dwindle";
        };

        group = {
          insert_after_current = false;
          "col.border_active" = "rgba(${col.base0D}bb)";
          "col.border_inactive" = "rgba(${col.base03}bb)";
          "col.border_locked_active" = "rgba(${col.base0B}bb)";
          "col.border_locked_inactive" = "rgba(${col.base03}bb)";

          groupbar = {
            "col.active" = "rgba(${col.base01}dd)";
            "col.inactive" = "rgba(${col.base00}dd)";
            "col.locked_active" = "rgba(${col.base09}dd)";
            "col.locked_inactive" = "rgba(${col.base00}dd)";
            height = 24;
            keep_upper_gap = false;
            render_titles = true;
            gradients = true;
            gradient_round_only_edges = true;
            gradient_rounding = 10;
            gradient_rounding_power = 2.5;
            font_family = "San Francisco Text";
            font_size = 14;
            text_color = "rgb(${col.base07})";
            text_color_inactive = "rgb(${col.base05})";
            font_weight_active = "semibold";
            font_weight_inactive = "medium";
            indicator_height = 0;
            gaps_in = 2;
            gaps_out = 2;
          };
        };

        decoration = {
          rounding = 6;
          active_opacity = 1.0;
          inactive_opacity = 0.66;
          shadow = {
            enabled = true;
            range = 18;
            render_power = 5;
            scale = 0.5;
            "color" = "rgba(1a1a1aee)";
          };
          blur = {
            enabled = true;
            size = 16;
            passes = 2;
            ignore_opacity = true;
            vibrancy = 0.4696;
            vibrancy_darkness = 0.75;
            noise = 0.0625;
            brightness = 0.35;
            contrast = 0.65;
            special = true;
          };
        };

        animations = {
          enabled = true;
        };

        dwindle = {
          smart_split = true;
          preserve_split = true;
        };

        master = {
          new_status = "master";
        };

        opengl = {
          nvidia_anti_flicker = false;
        };

        render = {
          direct_scanout = 1;
        };

        quirks = {
          prefer_hdr = 0;
        };

        misc = {
          disable_splash_rendering = true;
          enable_swallow = true;
          swallow_regex = "Alacritty";
          font_family = "Cantarell";
          disable_hyprland_logo = true;
          force_default_wallpaper = 2;
          mouse_move_enables_dpms = true;
          key_press_enables_dpms = true;
          vrr = false;
          focus_on_activate = true;
          allow_session_lock_restore = true;
          initial_workspace_tracking = 2;
          enable_anr_dialog = false;
        };

        input = {
          kb_layout = "us,us";
          kb_variant = ",colemak";
          kb_options = "grp:win_space_toggle,fkeys:basic_13-24";
          follow_mouse = 1;
          sensitivity = 0;
          touchpad.natural_scroll = false;
        };

      };

      # ---------------------------------------------------------
      # MONITORS, WORKSPACES, DEVICES, ANIMATIONS
      # `config = {...}` only reaches hyprlang "category.key" variables.
      # Keyword-style rules (monitor/workspace/device/curve/animation) each
      # need their own top-level hl.<name>(...) call, or Hyprland silently
      # drops them (list values nested under `config` are never iterated).
      # ---------------------------------------------------------

      curve = {
        _args = [
          "myBezier"
          {
            type = "bezier";
            points = [
              [ 0.25 0.9 ]
              [ 0.1 1.0 ]
            ];
          }
        ];
      };

      animation = [
        { leaf = "windows"; enabled = true; speed = 2.5; bezier = "myBezier"; }
        { leaf = "windowsOut"; enabled = true; speed = 5; bezier = "default"; style = "popin 80%"; }
        { leaf = "border"; enabled = true; speed = 10; bezier = "myBezier"; }
        { leaf = "borderangle"; enabled = true; speed = 8; bezier = "default"; }
        { leaf = "fade"; enabled = true; speed = 3; bezier = "myBezier"; }
        { leaf = "workspaces"; enabled = true; speed = 6; bezier = "myBezier"; }
      ];

      device = [
        {
          name = "metadot---das-keyboard-das-keyboard";
          repeat_rate = 50;
          repeat_delay = 250;
        }
      ];

      # 10 bit breaks Vesktop screen share
      monitor = [
        { output = "desc:${m1.desc}"; mode = "modeline ${m1.mode}"; position = m1.pos; scale = m1.scale; bitdepth = m1.bitdepth; }
        { output = "desc:${m2.desc}"; mode = "modeline ${m2.mode}"; position = m2.pos; scale = m2.scale; bitdepth = m2.bitdepth; }
      ];

      workspace_rule = [
        # Gaps only - border removal lives in `window_rule` below with an
        # explicit `match.float = false`, since a workspace_rule's border_size
        # is a blanket default that also strips borders from floating windows
        # sharing the workspace (which should always keep theirs).
        { workspace = "w[t1]"; gaps_out = 0; gaps_in = 0; }
        { workspace = "f[1]"; gaps_out = 0; gaps_in = 0; }

        { workspace = "1"; persistent = true; monitor = "desc:${m1.desc}"; default = true; }
        { workspace = "2"; persistent = true; monitor = "desc:${m1.desc}"; }
        { workspace = "3"; persistent = true; monitor = "desc:${m1.desc}"; }
        { workspace = "4"; persistent = true; monitor = "desc:${m1.desc}"; }
        { workspace = "5"; persistent = true; monitor = "desc:${m1.desc}"; }
        { workspace = "6"; persistent = true; monitor = "desc:${m2.desc}"; default = true; }
        { workspace = "7"; persistent = true; monitor = "desc:${m2.desc}"; }
        { workspace = "8"; persistent = true; monitor = "desc:${m2.desc}"; }
        { workspace = "9"; persistent = true; monitor = "desc:${m2.desc}"; }
        # TODO: find a better & more programmatic way to do this
        { workspace = "10"; persistent = true; monitor = "desc:${m3.desc}"; }
        { workspace = "11"; persistent = true; monitor = "desc:${m3.desc}"; default = true; }
        { workspace = "12"; persistent = true; monitor = "desc:${m3.desc}"; }
        { workspace = "13"; persistent = true; monitor = "desc:${m3.desc}"; }
        { workspace = "14"; persistent = true; monitor = "desc:${m3.desc}"; }
        { workspace = "15"; persistent = true; monitor = "desc:${m3.desc}"; }
      ];

      # Only strip the border from tiled windows in the single-tiled-window
      # case; floating windows keep theirs regardless of who else is on the
      # workspace (true fullscreen windows are borderless natively already).
      window_rule = [
        { match.workspace = "w[t1]"; match.float = false; border_size = 0; }
        { match.workspace = "f[1]"; match.float = false; border_size = 0; }
      ];

      # ---------------------------------------------------------
      # STARTUP
      # "exec-once" isn't a real hl.* call either; one-shot startup
      # commands are registered via hl.on("hyprland.start", fn).
      # home-manager's own systemd.enable (default true) already emits
      # the dbus-update-activation-environment call.
      # ---------------------------------------------------------

      on = {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("firefox & steam -silent & easyeffects --gapplication-service &", { workspace = "1 silent" })
              hl.exec_cmd("blueman-applet & nm-applet")
              hl.exec_cmd("waybar & eww daemon --no-daemonize & dunst")
              hl.exec_cmd("spotify", { workspace = "m silent" })
              hl.exec_cmd("obsidian", { workspace = "2 silent" })
              hl.exec_cmd("i=10; while ! ${util.commands.pgrep} -x easyeffects >/dev/null && [ $i -gt 0 ]; do sleep 1; ((i--)); done; vesktop & ts3client & cinny & disown", { workspace = "m silent" })
              hl.exec_cmd("hydroxide serve & sleep 2; thunderbird", { workspace = "7 silent" })
            end
          '')
        ];
      };

      # ---------------------------------------------------------
      # API FUNCTIONS
      # ---------------------------------------------------------

      bind = [
        # Black overlay for monitor (focus)
        (mkBind "${mod} + SHIFT + B" ''hl.dsp.exec_cmd("${util.script "eww-toggle-window"} overlay \"\" default")'')

        # Toggle mic mutes
        (mkBind "${mod} + F12" ''hl.dsp.exec_cmd("${util.script "teamspeak-toggle-mute"}")'')
        (mkBind "${mod} + XF86AudioMute" ''hl.dsp.exec_cmd("${util.script "teamspeak-toggle-mute"}")'')
        (mkBind "${mod} + Alt_R" ''hl.dsp.exec_cmd("${util.script "teamspeak-toggle-mute"}")'')

        # Enforce window/workspace mappings
        (mkBind "${mod} + SHIFT + R" ''hl.dsp.exec_cmd("${util.script "reset-window-positions"}")'')

        # Media controls
        (mkBind "XF86AudioRaiseVolume" ''hl.dsp.exec_cmd("${util.script "dunst-status-change"} volume up")'')
        (mkBind "XF86AudioLowerVolume" ''hl.dsp.exec_cmd("${util.script "dunst-status-change"} volume down")'')
        (mkBind "XF86AudioMute" ''hl.dsp.exec_cmd("${util.script "dunst-status-change"} volume mute")'')
        (mkBind "XF86AudioPlay" ''hl.dsp.exec_cmd("${util.commands.playerctl} play-pause")'')
        (mkBind "XF86AudioNext" ''hl.dsp.exec_cmd("${util.commands.playerctl} next")'')
        (mkBind "XF86AudioPrev" ''hl.dsp.exec_cmd("${util.commands.playerctl} previous")'')

        # Color picker
        (mkBind "${mod} + SHIFT + C" ''hl.dsp.exec_cmd("hyprpicker -nra")'')

        # Screenshot
        (mkBind "${mod} + SHIFT + S" ''hl.dsp.exec_cmd("_SLURP_HIGHLIGHT=${col.base0D} ${util.script "capture-image"} area '${mediaDir}/screenshots'")'')
        (mkBind "ALT + Print" ''hl.dsp.exec_cmd("${util.script "capture-image"} active '${mediaDir}/window-screenshots'")'')
        (mkBind "Print" ''hl.dsp.exec_cmd("${util.script "capture-image"} output '${mediaDir}/monitor-screenshots'")'')

        # Video capture
        (mkBind "CTRL + ${mod} + SHIFT + S" ''hl.dsp.exec_cmd("_SLURP_HIGHLIGHT=${col.base0E} ${util.script "capture-video"} region '${mediaDir}/recordings'")'')
        (mkBind "CTRL + ALT + Print" ''hl.dsp.exec_cmd("${util.script "capture-video"} window:active '${mediaDir}/recordings'")'')
        (mkBind "CTRL + Print" ''hl.dsp.exec_cmd("${util.script "capture-video"} monitor:active '${mediaDir}/recordings'")'')

        # Text capture
        (mkBind "${mod} + SHIFT + T" ''hl.dsp.exec_cmd("_SLURP_HIGHLIGHT=${col.base0F} ${util.script "capture-text"} '${mediaDir}/ocr-screenshots'")'')

        # Upload newest media file
        (mkBind "${mod} + SHIFT + U" ''hl.dsp.exec_cmd("${util.script "upload-newest-media"} \"${mediaDir}\"")'')

        # Launchers
        (mkBind "${mod} + Q" ''hl.dsp.exec_cmd("[float; size 873 427] ${terminal}")'')
        (mkBind "${mod} + R" ''hl.dsp.exec_cmd("${menu}")'')
        (mkBind "${mod} + F" ''hl.dsp.exec_cmd("${fileManager}")'')
        (mkBind "${mod} + SHIFT + F" ''hl.dsp.exec_cmd("${fileSearch}")'')
        (mkBind "pause" ''hl.dsp.exec_cmd("${fileSearch}")'')

        # Exit hyprland
        (mkBind "${mod} + CTRL + M" ''hl.dsp.exit()'')

        # Close window
        (mkBind "${mod} + C" ''hl.dsp.window.close()'')

        # Force close window
        (mkBind "${mod} + CTRL + C" ''hl.dsp.exec_cmd("kill -9 \"$(${util.commands.hyprctl} -j activewindow | ${util.commands.gojq} -r '.pid')\"")'')

        # Tiling shortcuts
        (mkBind "${mod} + V" ''hl.dsp.window.float({ action = "toggle" })'')
        (mkBind "${mod} + P" ''hl.dsp.window.pseudo()'')
        (mkBind "${mod} + A" ''hl.dsp.window.pin()'')
        (mkBind "${mod} + J" ''hl.dsp.layout("togglesplit")'')
        
        (mkBind "${mod} + left" ''hl.dsp.focus({ direction = "l" })'')
        (mkBind "${mod} + right" ''hl.dsp.focus({ direction = "r" })'')
        (mkBind "${mod} + up" ''hl.dsp.focus({ direction = "u" })'')
        (mkBind "${mod} + down" ''hl.dsp.focus({ direction = "d" })'')
        
        (mkBind "${mod} + G" ''hl.dsp.group.toggle()'')
        (mkBind "${mod} + L" ''hl.dsp.group.lock()'')

        # Mouse move + resize
        (mkBindFlag "${mod} + mouse:272" ''hl.dsp.window.drag()'' (lua "{ mouse = true }"))
        (mkBindFlag "${mod} + mouse:273" ''hl.dsp.window.resize()'' (lua "{ mouse = true }"))
 
        # Workspace fullscreen
        (mkBind "${mod} + SHIFT + up" ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'')
        (mkBind "${mod} + F11" ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'')
        (mkBind "${mod} + ALT + F11" ''hl.dsp.window.fullscreen_state({ internal = 0, client = 3 })'')

        # Special workspace
        (mkBind "${mod} + grave" ''hl.dsp.workspace.toggle_special("magic")'')
        (mkBind "${mod} + SHIFT + grave" ''hl.dsp.window.move({ workspace = "special:magic" })'')

        # Navigate across numbered workspaces
        (mkBind "${mod} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
        (mkBind "${mod} + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')

        ## --- View workspace ---
        ## Focus the workspace and then make sure it's visible on the intended monitor

        ## "go to workspace" shortcuts are split across monitors 1 and 2

        # m1
        (mkBind "${mod} + 1" ''hl.dsp.focus({ workspace = "1" })'')
        (mkBind "${mod} + 2" ''hl.dsp.focus({ workspace = "2" })'')
        (mkBind "${mod} + 3" ''hl.dsp.focus({ workspace = "3" })'')
        (mkBind "${mod} + 4" ''hl.dsp.focus({ workspace = "4" })'')
        (mkBind "${mod} + 5" ''hl.dsp.focus({ workspace = "5" })'')
        (mkBind "${mod} + 1" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 1 monitor:desc:${m1.desc}")'')
        (mkBind "${mod} + 2" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 2 monitor:desc:${m1.desc}")'')
        (mkBind "${mod} + 3" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 3 monitor:desc:${m1.desc}")'')
        (mkBind "${mod} + 4" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 4 monitor:desc:${m1.desc}")'')
        (mkBind "${mod} + 5" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 5 monitor:desc:${m1.desc}")'')

        # m2
        (mkBind "${mod} + 6" ''hl.dsp.focus({ workspace = "6" })'')
        (mkBind "${mod} + 7" ''hl.dsp.focus({ workspace = "7" })'')
        (mkBind "${mod} + 8" ''hl.dsp.focus({ workspace = "8" })'')
        (mkBind "${mod} + 9" ''hl.dsp.focus({ workspace = "9" })'')
        (mkBind "${mod} + 0" ''hl.dsp.focus({ workspace = "10" })'')
        (mkBind "${mod} + 6" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 6 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + 7" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 7 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + 8" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 8 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + 9" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 9 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + 0" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 10 monitor:desc:${m2.desc}")'')

        ## "go to alternate workspace" shortcuts are split across monitors 2 and 3 (can change to 4 by increasing offsets)
        
        # m2
        (mkBind "${mod} + ALT + 1" ''hl.dsp.focus({ workspace = "6" })'')
        (mkBind "${mod} + ALT + 2" ''hl.dsp.focus({ workspace = "7" })'')
        (mkBind "${mod} + ALT + 3" ''hl.dsp.focus({ workspace = "8" })'')
        (mkBind "${mod} + ALT + 4" ''hl.dsp.focus({ workspace = "9" })'')
        (mkBind "${mod} + ALT + 5" ''hl.dsp.focus({ workspace = "10" })'')
        (mkBind "${mod} + ALT + 1" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 6 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + ALT + 2" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 7 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + ALT + 3" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 8 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + ALT + 4" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 9 monitor:desc:${m2.desc}")'')
        (mkBind "${mod} + ALT + 5" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 10 monitor:desc:${m2.desc}")'')

        # m3
        (mkBind "${mod} + ALT + 6" ''hl.dsp.focus({ workspace = "11" })'')
        (mkBind "${mod} + ALT + 7" ''hl.dsp.focus({ workspace = "12" })'')
        (mkBind "${mod} + ALT + 8" ''hl.dsp.focus({ workspace = "13" })'')
        (mkBind "${mod} + ALT + 9" ''hl.dsp.focus({ workspace = "14" })'')
        (mkBind "${mod} + ALT + 0" ''hl.dsp.focus({ workspace = "15" })'')
        (mkBind "${mod} + ALT + 6" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 11 monitor:desc:${m3.desc}")'')
        (mkBind "${mod} + ALT + 7" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 12 monitor:desc:${m3.desc}")'')
        (mkBind "${mod} + ALT + 8" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 13 monitor:desc:${m3.desc}")'')
        (mkBind "${mod} + ALT + 9" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 14 monitor:desc:${m3.desc}")'')
        (mkBind "${mod} + ALT + 0" ''hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 15 monitor:desc:${m3.desc}")'')

        ## --- Move to workspace ---
        ## Moves the current window to the intended workspace

        # m1
        (mkBind "${mod} + SHIFT + 1" ''hl.dsp.window.move({ workspace = "1" })'')
        (mkBind "${mod} + SHIFT + 2" ''hl.dsp.window.move({ workspace = "2" })'')
        (mkBind "${mod} + SHIFT + 3" ''hl.dsp.window.move({ workspace = "3" })'')
        (mkBind "${mod} + SHIFT + 4" ''hl.dsp.window.move({ workspace = "4" })'')
        (mkBind "${mod} + SHIFT + 5" ''hl.dsp.window.move({ workspace = "5" })'')
        # m2
        (mkBind "${mod} + SHIFT + 6" ''hl.dsp.window.move({ workspace = "6" })'')
        (mkBind "${mod} + SHIFT + 7" ''hl.dsp.window.move({ workspace = "7" })'')
        (mkBind "${mod} + SHIFT + 8" ''hl.dsp.window.move({ workspace = "8" })'')
        (mkBind "${mod} + SHIFT + 9" ''hl.dsp.window.move({ workspace = "9" })'')
        (mkBind "${mod} + SHIFT + 0" ''hl.dsp.window.move({ workspace = "10" })'')
        # m2 again
        (mkBind "${mod} + ALT + SHIFT + 1" ''hl.dsp.window.move({ workspace = "6" })'')
        (mkBind "${mod} + ALT + SHIFT + 2" ''hl.dsp.window.move({ workspace = "7" })'')
        (mkBind "${mod} + ALT + SHIFT + 3" ''hl.dsp.window.move({ workspace = "8" })'')
        (mkBind "${mod} + ALT + SHIFT + 4" ''hl.dsp.window.move({ workspace = "9" })'')
        (mkBind "${mod} + ALT + SHIFT + 5" ''hl.dsp.window.move({ workspace = "10" })'')
        # m3  
        (mkBind "${mod} + ALT + SHIFT + 6" ''hl.dsp.window.move({ workspace = "11" })'')
        (mkBind "${mod} + ALT + SHIFT + 7" ''hl.dsp.window.move({ workspace = "12" })'')
        (mkBind "${mod} + ALT + SHIFT + 8" ''hl.dsp.window.move({ workspace = "13" })'')
        (mkBind "${mod} + ALT + SHIFT + 9" ''hl.dsp.window.move({ workspace = "14" })'')
        (mkBind "${mod} + ALT + SHIFT + 0" ''hl.dsp.window.move({ workspace = "15" })'') 
      ];
    };
  };
}