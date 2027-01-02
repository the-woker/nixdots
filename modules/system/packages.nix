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
      age
      alsa-utils
      aria2
      avahi
      blueman
      bluetui
      bluez-experimental
      brightnessctl
      bt-connect
      btop
      clang
      clang-tools
      cmake
      curl
      dig
      direnv
      dmidecode
      exfat
      fastfetch
      fd
      ffmpeg
      file
      freefont_ttf
      fzf
      ghostscript
      ghostty
      git
      github-cli
      glfw
      glslang
      gnat15
      gnumake
      grim
      gum
      helvum
      icu
      jellyfin-desktop
      jq
      libclang
      libreoffice
      limine-full
      lm_sensors
      lswt
      lua
      luarocks
      masterpdfeditor4
      mkvtoolnix
      mpv
      nftables
      nil
      ninja
      nix-prefetch-github
      nix-search-tv
      nixfmt
      nixpkgs-fmt
      nodejs
      nvtop
      openrgb
      pamixer
      paps
      pciutils
      pdfminer
      pinentry-gnome3
      playerctl
      protonmail-desktop
      protonup-qt
      psmisc
      python3
      ranger
      recomplauncher
      rofi
      satty
      slurp
      smem
      sops
      spotifywm
      starship
      stylua
      thunderbird-bin
      tmux
      trash-cli
      unrar
      unzip
      upscayl-ncnn
      usbutils
      uxplay
      vesktop
      vim
      vlc
      vulkan-headers
      vulkan-loader
      vulkan-validation-layers
      wbg
      wget
      wine
      wl-clip-persist
      wl-clipboard
      wl-color-picker
      wofi
      wtype
      xrdb
      yt-dlp
      zip
      zoxide
      zsh
    ]
    ++ (with pkgs.unstable; [
      ])
    ++ map targetSystem (
      with inputs; [
        bbport
        c
        fibpass
        mysort
        newp
        nu
        quad
      ]
    );
}
