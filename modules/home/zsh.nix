{
  lib,
  settings,
  config,
  ...
}: let
  cfg = settings.homeSettings.zsh;
in {
  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        upscale = "upscayl-bin -m /run/current-system/sw/share/upscayl-ncnn/models -n digital-art-4x -i";
        ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}'";
        pkg = "nvim ~/nixdots/modules/system/packages.nix && nrs";
        npa = "nix profile add .";
        bye = "shutdown -h now";
        nrs =
          if settings.hostname == "desktop"
          then "sudo nixos-rebuild switch --flake ~/nixdots#desktop"
          else ''
            if timeout 3 bash -c '</dev/tcp/desktop.tailda839b.ts.net/22' 2>/dev/null; then
              sudo nixos-rebuild switch \
                --flake ~/nixdots#thinkpad \
                --build-host ratjerky@desktop.tailda839b.ts.net \
                --elevate=sudo
            else
              echo "Desktop unreachable, building locally..."
              sudo nixos-rebuild switch --flake ~/nixdots#thinkpad --option extra-substituters "" --option builders ""
            fi
          '';
        nr = "nix run";
        nb = "nix build";
        hms = "home-manager switch --flake ~/nixdots#${settings.name}@${settings.hostname}";
        nfu = "nix flake update";
        tat = "tmux attach -t";
        tns = "tmux new-session";
        f = "clear; fastfetch";
        nv = "nvim";
        ls = "ls --color=auto";
        grep = "grep --color=auto";
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        xterm = "xterm -bg black -fg white";
        kbdbrightnessdwn = "sudo brightnessctl -d smc::kbd_backlight set 5%-";
        kbdbrightnessup = "sudo brightnessctl -d smc::kbd_backlight set +5%";
        td = "tmux detach";
        ta = "tmux attach";
        py = "python";
        headp = "bluetoothctl connect 9C:DE:F0:52:E1:0B";
        gph = "git push";
        gpl = "git pull";
        gc = "git commit -m";
        ga = "git add";
        gcl = "git clone --depth 1";
        gd = "git diff";
        gdh = "git diff HEAD";
        e = "$EDITOR";
      };

      sessionVariables = {
        LS_COLORS = "di=0;35:fi=0;37:ln=0;36:so=0;32:pi=0;33:ex=0;31:";
        SOPS_AGE_KEY_FILE = "$HOME/.config/sops/age/keys.txt";
        SDL_VIDEODRIVER = "x11";
        CC = "gcc";
        CXX = "g++";
        CMAKE_GENERATOR = "Ninja";
        EDITOR = "nvim";
        BAT_THEME = "base16";
        TZDIR = "/etc/zoneinfo";
      };
      siteFunctions = {
        lab = lib.mkIf (settings.hostname == "desktop") ''
          case "$1" in
            off)
              echo "Stopping homelab services..."
              sudo systemctl stop homelab.target
              ;;
            on)
              echo "Starting homelab services..."
              sudo systemctl start homelab.target
              ;;
            status)
              if systemctl is-active --quiet homelab.target; then
                echo "Homelab: ON"
              else
                echo "Homelab: OFF"
              fi
              ;;
            *)
              echo "Usage: lab {on|off|status}"
              return 1
              ;;
          esac
        '';
      };
      initContent = ''
        setopt interactivecomments
        bindkey -s '^T' '[ -z "$TMUX" ] && tmux\n'
        bindkey -s '^E' 'y\n'

        # eval "$(starship init zsh)"
        # eval "$(zoxide init zsh)"
        # eval "$(direnv hook zsh)"

        if [[ -o interactive ]]; then
          echo -ne '\e[6 q'
        fi
      '';
    };

    programs = {
      starship.enable = true;
      zoxide.enable = true;
      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}
