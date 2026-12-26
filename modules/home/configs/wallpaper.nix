{
  pkgs,
  lib,
  settings,
  ...
}: let
  cfg = settings.homeSettings.wallpaper;
  palette = {
    red_bright = "#d40000";
    red_deep = "#850505";
    red_glow = "#ff3b47";
    black_soft = "#221b1d";
    black_mid = "#161213";
    black_matte = "#0d0b0c";
    white = "#f0eded";
    ink = "#09090b";
  };

  wofiWallConf = pkgs.writeText "wofi-wallpaper.conf" ''
    width=820
    height=520
    location=center
    show=dmenu
    prompt=Select Wallpaper
    layer=overlay

    columns=3
    image_size=250x141
    allow_images=true
    insensitive=true
    hide_scroll=true
    sort_order=alphabetical
  '';

  wofiWallStyle = pkgs.writeText "wofi-wallpaper.css" ''
    window {
      background-color: ${palette.black_matte};
      color: ${palette.white};
      font-family: "JetBrainsMono Nerd Font", "FiraCode Nerd Font", monospace;
      font-size: 13px;
      font-weight: bold;
      border-radius: 8px;
      border: 2px solid ${palette.black_soft};
    }

    #input {
      margin: 6px;
      padding: 6px 12px;
      border-radius: 6px;
      border: 1px solid ${palette.black_soft};
      background-color: ${palette.black_mid};
      color: ${palette.white};
    }

    #input:focus {
      border: 1px solid ${palette.red_bright};
      box-shadow: none;
      outline: none;
    }

    #inner-box {
      margin: 4px;
      background-color: transparent;
    }

    #outer-box {
      margin: 4px;
      background-color: transparent;
    }

    #scroll {
      margin: 0px;
      background-color: transparent;
    }

    #text {
      font-size: 0px;
      color: transparent;
      margin: 0px;
      padding: 0px;
    }

    #entry {
      padding: 4px;
      margin: 2px;
      border-radius: 6px;
      border: 2px solid transparent;
      background-color: transparent;
    }

    #entry:selected {
      background-color: ${palette.red_deep};
      border: 2px solid ${palette.red_bright};
    }

    #img {
      margin: 0px;
      border-radius: 4px;
      background-color: ${palette.ink};
    }
  '';

  wallpicker = pkgs.writeShellApplication {
    name = "wallpicker";
    runtimeInputs = with pkgs; [wofi wbg imagemagick procps coreutils findutils];
    text = ''
      WALL_DIR="''${1:-$HOME/Wallpapers}"
      CACHE_DIR="$HOME/.cache/wallpicker-thumbs"
      mkdir -p "$CACHE_DIR"

      CHOICE=$(
        find "$WALL_DIR" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort | while read -r img; do
          hash=$(sha256sum "$img" | cut -d' ' -f1)
          thumb="$CACHE_DIR/$hash.png"
          [ -f "$thumb" ] || magick "$img" -thumbnail 250x141^ -gravity center -extent 250x141 "$thumb"
          printf 'img:%s:text:%s\n' "$thumb" "$(basename "$img")"
        done | wofi -c "${wofiWallConf}" -s "${wofiWallStyle}"
      )

      [ -z "$CHOICE" ] && exit 0
      FILENAME="''${CHOICE##*:text:}"
      SELECTED=$(find "$WALL_DIR" -maxdepth 2 -type f -name "$FILENAME" | head -n 1)

      if [ -n "$SELECTED" ]; then
        pkill -x wbg || true
        wbg "$SELECTED" >/dev/null 2>&1 &
      fi
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    home.packages = [wallpicker];
  };
}
