{...}: let
  primary-accent = "#d40000";
  secondary-accent = "#850505";
  third-accent = "#c40606";
in {
  programs.waybar = {
    enable = true;
    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "JetBrainsMono Nerd Font", "FiraCode Nerd Font", monospace;
        font-size: 13px;
        font-weight: bold;
        padding: 0;
        margin: 0;
      }

      window#waybar {
        background-color: rgba(0, 0, 0, 0);
        color: #ffffff;
        min-height: 34px;
      }

      #workspaces {
        background-color: #0a0a0a;
        border: 1px solid #242424;
        border-radius: 6px;
        padding: 0px 6px;
        margin: 2px 0px 2px 8px;
      }

      /* Occupied workspaces (not empty, not currently active) */
      #workspaces button {
        color: ${third-accent};
        background-color: transparent;
        border: none;
        border-radius: 4px;
        min-width: 0;
        padding: 0px 8px;
        margin: 1px 2px;
      }

      /* Empty workspaces */
      #workspaces button.empty {
        color: ${secondary-accent};
      }

      /* Focused / active workspace */
      #workspaces button.active {
        color: ${primary-accent};
      }

      #workspaces button:hover {
        box-shadow: none;
        text-shadow: none;
        background: transparent;
      }

      #mpris,
      #window,
      #submap {
        background-color: #0a0a0a;
        color: ${primary-accent};
        border: 1px solid #242424;
        border-radius: 6px;
        padding: 0px 10px;
        margin: 2px 0px 2px 8px;
      }

      /* Hide window pill when no window is focused */
      window#waybar.empty #window {
        background-color: transparent;
        border: none;
        padding: 0;
        margin: 0;
      }

      #mpris.paused {
        color: ${secondary-accent};
      }

      #clock,
      #wireplumber,
      #battery,
      #memory {
        background-color: #0a0a0a;
        color: ${primary-accent};
        border: 1px solid #242424;
        border-radius: 6px;
        padding: 0px 10px;
        margin: 2px 8px 2px 0px;
      }
    '';
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 34;
        spacing = 0;
        margin-top = 0;
        margin-bottom = 0;
        margin-left = 0;
        margin-right = 0;

        modules-left = [
          "mpris"
          "hyprland/window"
        ];
        modules-center = [
          "hyprland/workspaces"
          "hyprland/submap"
        ];
        modules-right = [
          "clock"
          "wireplumber"
          "battery"
          "memory"
        ];

        "hyprland/workspaces" = {
          format = "{icon}";
          format-icons = {
            default = "";
          };
          persistent-workspaces = {
            "*" = 9;
          };
          on-click = "activate";
        };

        "hyprland/window" = {
          format = "{title}";
          max-length = 45;
          separate-outputs = true;
        };

        "hyprland/submap" = {
          format = "{}";
          tooltip = false;
        };

        battery = {
          interval = 30;
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{capacity}% {icon}";
          format-charging = "{capacity}% ϟ";
          format-alt = "{time} {icon}";
          format-icons = ["" "" "" "" ""];
        };

        mpris = {
          format = "{player_icon} {title} - {artist} - {album}";
          dynamic-order = ["title" "artist" "album" "position"];
          format-paused = "{status_icon} <i>{title} - {artist} - {album}</i>";
          max-length = 40;
          player-icons = {
            default = "▶ ";
            spotify = " ";
            firefox = " ";
          };
          status-icons = {
            paused = "⏸ ";
          };
        };

        clock = {
          timezone = "America/Vancouver";
          format = "⏲ {:%H:%M}";
        };

        wireplumber = {
          format = "{volume}% 󰕾";
          format-muted = "󰖁";
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        memory = {
          interval = 5;
          format = " {used:.2f}GiB";
          tooltip-format = "Total: {total:.2f}GiB\nAvailable: {avail:.2f}GiB\nSwap Used: {swapUsed:.2f}GiB";
        };
      };
    };
  };
}
