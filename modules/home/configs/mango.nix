{
  pkgs,
  settings,
  inputs,
  config,
  ...
}: let
  tomlFormat = pkgs.formats.toml {};

  tagBinds = builtins.listToAttrs (builtins.concatMap (i: [
    {
      name = "SUPER+${toString i}";
      value = "view,${toString i}";
    }
    {
      name = "SUPER+SHIFT+${toString i}";
      value = "tag,${toString i}";
    }
    {
      name = "SUPER+CTRL+${toString i}";
      value = "toggleview,${toString i}";
    }
  ]) (builtins.genList (x: x + 1) 9));
  copy-vw = pkgs.writeShellApplication {
    name = "copy-vw";
    runtimeInputs = with pkgs; [wl-clipboard coreutils];
    text = ''
      SECRET="/run/secrets/vaultwarden-password"
      [ -r "$SECRET" ] || exit 1

      tr -d '\r\n' < "$SECRET" | wl-copy --sensitive --paste-once

      (
        sleep 20
        wl-copy --clear
      ) >/dev/null 2>&1 &
    '';
  };
  toggle-wofi = pkgs.writeShellApplication {
    name = "toggle-wofi";

    runtimeInputs = with pkgs; [
      coreutils
      procps
      wofi
    ];

    text = ''
      mode="''${1:-drun}"

      if pid="$(pgrep -x '.wofi-wrapped' | head -n1 || true)" && [ -n "''${pid:-}" ]; then
        kill "$pid"
        exit 0
      fi

      exec wofi --show "$mode"
    '';
  };
in {
  imports = [inputs.mango.hmModules.mango];
  wayland.windowManager.mango.enable = true;
  home.packages = [copy-vw toggle-wofi];

  xdg = {
    enable = true;
    configHome = "${config.home.homeDirectory}/.config";
  };

  xdg.configFile."mango/config.toml".source = tomlFormat.generate "mango-config.toml" {
    env = {
      WLR_DRM_NO_ATOMIC = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
    };

    global = {
      exec_once = [
        "bt-connect 58:18:62:ED:6A:27"
        "waybar"
        "mpris-proxy"
        "wbg -s /home/${settings.name}/nixdots/hosts/berserk.png"
        "veila lock"
      ];

      circle_layout = "tile,monocle";
      monocle_tab_mode = 0;
      tap_to_click = 0;

      blur = 1;
      blur_optimized = 0;
      blur_params_radius = 5;
      blur_params_num_passes = 2;
      border_px = 0;
      gap_inner_horizontal = 0;
      gap_inner_vertical = 0;
      gap_outer_horizontal = 0;
      gap_outer_vertical = 0;
      focused_opacity = 1.0;
      unfocused_opacity = 1.0;

      animations = 1;
      animation_type_open = "slide";
      animation_type_close = "slide";
      animation_duration_open = 400;
      animation_duration_close = 800;

      animation_curve_open = [0.46 1.0 0.29 1];
      animation_curve_close = [0.08 0.92 0 1];
    };

    rule = {
      tag_rule = [
        {
          id = "*";
          layout_name = "tile";
        }
      ];

      monitor_rule = [
        {
          name =
            if settings.hostname == "thinkpad"
            then "eDP-1"
            else "HDMI-A-1";
          width = 1920;
          height = 1080;
          refresh =
            if settings.hostname == "desktop"
            then 120
            else 60;
          x = 0;
          y = 0;
          scale = 1;
        }
      ];

      window_rule = [
        {
          app_id = "foot";
          focused_opacity = 0.85;
          unfocused_opacity = 0.8;
        }
      ];
    };

    bind.default =
      {
        "SUPER+r" = "reload_config";
        "SUPER+b" = "spawn,librewolf";
        "SUPER+q" = "killclient";
        "SUPER+w" = "spawn_shell,wallpicker";
        "SUPER+v" = "spawn,${copy-vw}/bin/copy-vw";
        "SUPER+space" = "spawn,${toggle-wofi}/bin/toggle-wofi";
        "NONE+XF86AudioRaiseVolume" = "spawn,wpctl set-volume @DEFAULT_SINK@ 2%+";
        "NONE+XF86AudioLowerVolume" = "spawn,wpctl set-volume @DEFAULT_SINK@ 2%-";
        "NONE+XF86AudioNext" = "spawn,playerctl next";
        "NONE+XF86AudioPrev" = "spawn,playerctl previous";
        "NONE+XF86AudioPlay" = "spawn,playerctl play-pause";
        "SUPER+Return" = "spawn,${settings.homeSettings.terminal}";
        "SUPER+SHIFT+q" = "quit";
        "SUPER+semicolon" = "viewtoleft_have_client";
        "SUPER+apostrophe" = "viewtoright_have_client";
        "SUPER+f" = "spawn_shell,mmsg dispatch switch_layout && pkill -SIGUSR1 waybar";
        "SUPER+SHIFT+f" = "togglefullscreen";
        "ALT+R" = "setkeymode,resize";
        "SUPER+h" = "focusdir,left";
        "SUPER+j" = "focusdir,down";
        "SUPER+k" = "focusdir,up";
        "SUPER+l" = "focusdir,right";

        "SUPER+SHIFT+h" = "exchange_client,left";
        "SUPER+SHIFT+j" = "exchange_client,down";
        "SUPER+SHIFT+k" = "exchange_client,up";
        "SUPER+SHIFT+l" = "exchange_client,right";
      }
      // tagBinds
      // (
        if settings.hostname == "thinkpad"
        then {
          "NONE+XF86MonBrightnessUp" = "spawn,brightnessctl set 5%+";
          "NONE+XF86MonBrightnessDown" = "spawn,brightnessctl set 5%-";
          "SHIFT+XF86MonBrightnessUp" = "spawn,brightnessctl set 100%";
          "SHIFT+XF86MonBrightnessDown" = "spawn,brightnessctl set 1%";
        }
        else {}
      );
  };
}
