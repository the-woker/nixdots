{
  lib,
  settings,
  pkgs,
  ...
}: let
  cfg = settings.homeSettings.hypr;

  tagBinds = builtins.concatMap (
    i: let
      ws = toString i;
    in [
      {
        _args = [
          (lib.generators.mkLuaInline ''mod .. " + ${ws}"'')
          (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = ${ws} })")
        ];
      }
      {
        _args = [
          (lib.generators.mkLuaInline ''mod .. " + SHIFT + ${ws}"'')
          (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = ${ws}, follow = false })")
        ];
      }
      {
        _args = [
          (lib.generators.mkLuaInline ''mod .. " + CTRL + ${ws}"'')
          (lib.generators.mkLuaInline ''hl.dsp.workspace.toggle_special("${ws}")'')
        ];
      }
    ]
  ) (builtins.genList (x: x + 1) 9);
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
  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      extraConfig = ''
        hl.on("window.open", function()
          hl.exec_cmd("pw-play --volume 0.05 ${./hi.wav}")
        end)

        hl.on("window.close", function()
          hl.exec_cmd("pw-play --volume 0.1 ${./bye.wav}")
        end)
      '';
      enable = true;
      systemd.enable = false;
      settings = {
        config = {
          general = {
            border_size = 0;
            gaps_out = 0;
          };
          decoration = {
            shadow = {
              offset = "0 5";
              color = "rgba(00000099)";
            };
          };
        };

        mod = {
          _var = "SUPER";
        };

        bind =
          [
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + Space\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${toggle-wofi}/bin/toggle-wofi\")")
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + V\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"${copy-vw}/bin/copy-vw\")")
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + Q\"")
                (lib.generators.mkLuaInline "hl.dsp.window.close()")
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + B\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"librewolf\")")
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + B\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"wallpicker\")")
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + Return\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"ghostty\")")
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline "\"XF86AudioRaiseVolume\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"wpctl set-volume @DEFAULT_SINK@ 2%+\")")
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline "\"XF86AudioLowerVolume\"")
                (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"wpctl set-volume @DEFAULT_SINK@ 2%-\")")
              ];
            }
            # mouse movements
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + mouse:272\"")
                (lib.generators.mkLuaInline "hl.dsp.window.drag()")
                {mouse = true;}
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + mouse:273\"")
                (lib.generators.mkLuaInline "hl.dsp.window.resize()")
                {mouse = true;}
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline "mod .. \" + ALT + mouse:272\"")
                (lib.generators.mkLuaInline "hl.dsp.window.resize()")
                {mouse = true;}
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + h"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "left" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + j"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "down" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + k"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "up" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + l"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "right" })'')
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + SHIFT + h"'')
                (lib.generators.mkLuaInline ''hl.dsp.window.swap({ direction = "left" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + SHIFT + j"'')
                (lib.generators.mkLuaInline ''hl.dsp.window.swap({ direction = "down" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + SHIFT + k"'')
                (lib.generators.mkLuaInline ''hl.dsp.window.swap({ direction = "up" })'')
              ];
            }
            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + SHIFT + l"'')
                (lib.generators.mkLuaInline ''hl.dsp.window.swap({ direction = "right" })'')
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + semicolon"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "e-1" })'')
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + apostrophe"'')
                (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "e+1" })'')
              ];
            }

            {
              _args = [
                (lib.generators.mkLuaInline ''mod .. " + SHIFT + q"'')
                (lib.generators.mkLuaInline ''hl.dsp.exit()'')
              ];
            }
          ]
          ++ tagBinds;

        on = {
          _args = [
            "hyprland.start"
            (lib.generators.mkLuaInline "function()\n  hl.exec_cmd(\"waybar\")\nend")
            (lib.generators.mkLuaInline "function()\n  hl.exec_cmd(\"mpris-proxy\")\nend")
            (lib.generators.mkLuaInline "function()\n  hl.exec_cmd(\"wbg -s /home/${settings.name}/nixdots/hosts/berserk.png\")\nend")
            (lib.generators.mkLuaInline "function()\n  hl.exec_cmd(\"hyprlock\")\nend")
          ];
        };
      };
    };
  };
}
