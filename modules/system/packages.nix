{
  pkgs,
  inputs,
  config,
  ...
}: let
  targetSystem = pkg: pkg.packages.x86_64-linux.default;

  bt-connect = pkgs.writeShellApplication {
    name = "bt-connect";

    runtimeInputs = with pkgs; [
      bluez
      gnugrep
      coreutils
    ];

    text = ''
      DEVICE="''${1:-}"

      if [[ -z "$DEVICE" ]]; then
        echo "Usage: $(basename "$0") <MAC_ADDRESS>" >&2
        exit 1
      fi

      if [[ ! "$DEVICE" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]]; then
        echo "Error: Invalid MAC address format '$DEVICE'." >&2
        exit 1
      fi

      bluetoothctl power on >/dev/null

      if bluetoothctl info "$DEVICE" | grep -q "Connected: yes"; then
        bluetoothctl disconnect "$DEVICE"
        sleep 1
        bluetoothctl connect "$DEVICE"
      else
        bluetoothctl connect "$DEVICE"
      fi
    '';
  };

  rbw-sops-register = pkgs.writeShellApplication {
    name = "rbw-sops-register";
    runtimeInputs = with pkgs; [coreutils rbw];
    text = ''
            CONFIG_FILE="$HOME/.config/rbw/config.json"
            CLIENT_ID_FILE="/run/secrets/bitwarden/client_id"
            CLIENT_SECRET_FILE="/run/secrets/bitwarden/client_secret"

            if [ ! -r "$CLIENT_ID_FILE" ] || [ ! -r "$CLIENT_SECRET_FILE" ]; then
              echo "Error: SOPS secrets not readable at /run/secrets/bitwarden/" >&2
              exit 1
            fi

            TMP_DIR=$(mktemp -d)
            TMP_PINENTRY="$TMP_DIR/pinentry"
            TMP_STATE="$TMP_DIR/step1_done"

            cleanup() {
              rm -rf "$TMP_DIR"
              if [ -f "$CONFIG_FILE" ] && [ ! -L "$CONFIG_FILE" ]; then
                rm -f "$CONFIG_FILE"
                sudo /run/current-system/activate
              fi
              rbw stop-agent || true
            }
            trap cleanup EXIT

            cat << EOF > "$TMP_PINENTRY"
      #!/bin/sh
      echo "OK Pleased to meet you"
      while read -r cmd rest; do
        case "\$cmd" in
          GETPIN)
            if [ ! -f "$TMP_STATE" ]; then
              touch "$TMP_STATE"
              printf "D %s\nOK\n" "\$(tr -d '\r\n' < "$CLIENT_ID_FILE")"
            else
              printf "D %s\nOK\n" "\$(tr -d '\r\n' < "$CLIENT_SECRET_FILE")"
            fi
            ;;
          BYE)
            echo "OK closing connection"
            exit 0
            ;;
          *)
            echo "OK"
            ;;
        esac
      done
      EOF
            chmod +x "$TMP_PINENTRY"

            if [ -L "$CONFIG_FILE" ]; then
              cp --remove-destination "$(readlink -f "$CONFIG_FILE")" "$CONFIG_FILE"
              chmod 600 "$CONFIG_FILE"
            fi

            rbw config set pinentry "$TMP_PINENTRY"
            rbw stop-agent || true
            rbw register
    '';
  };
in {
  nixpkgs.overlays = [
    (final: prev: {
      moldStdenv = prev.stdenvAdapters.useMoldLinker prev.stdenv;
      withMold = pkg: pkg.override {stdenv = final.moldStdenv;};
      unstable = import inputs.nixpkgs-unstable {
        system = prev.stdenv.hostPlatform.system;
        config.allowUnfree = config.nixpkgs.config.allowUnfree or true;
      };
    })
  ];
  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
  ];
  environment.systemPackages = with pkgs;
    [
      vim
      wget
      curl
      git
      luarocks
      zsh
      playerctl
      pamixer
      zoxide
      starship
      blueman
      nodejs
      clang
      clang-tools
      libclang
      lua
      stylua
      unzip
      glslang
      vulkan-headers
      vulkan-loader
      vulkan-validation-layers
      cmake
      ninja
      btop
      nixpkgs-fmt
      nil
      fzf
      direnv
      fastfetch
      alsa-utils
      gnat15
      nix-prefetch-github
      freefont_ttf
      glfw
      zip
      python3
      file
      icu
      age
      sops
      vlc
      protonup-qt
      unrar
      jq
      limine-full
      wl-clipboard
      grim
      satty
      slurp
      ffmpeg
      wl-color-picker
      tmux
      usbutils
      psmisc
      yt-dlp
      nvtop
      lm_sensors
      dmidecode
      wine
      nix-search-tv
      bluez-experimental
      nixfmt
      bluetui
      uxplay
      avahi
      gum
      helvum
      wofi
      github-cli
      upscayl-ncnn
      pciutils
      wl-clip-persist
      masterpdfeditor4
      brightnessctl
      smem
      gnumake
      spotifywm
      pdfminer
      fd
      bt-connect
      ghostscript
      paps
      vesktop
      lswt
      thunderbird-bin
      ranger
      rbw
      pinentry-gnome3
      wtype
      rofi-rbw-wayland
      rofi
      rbw-sops-register
      bitwarden-desktop
      wbg
      xrdb
      libreoffice
      protonmail-desktop
    ]
    ++ (with pkgs.unstable; [
      ])
    ++ map targetSystem (
      with inputs; [
        st-wl
        newp
        quad
        fibpass
        nu
      ]
    );
}
