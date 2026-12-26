{pkgs, ...}: let
  current-pane-hostname = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "current-pane-hostname";
    version = "unstable-2025-01-01";
    rtpFilePath = "current_pane_hostname.tmux";
    src = pkgs.fetchFromGitHub {
      owner = "soyuka";
      repo = "tmux-current-pane-hostname";
      rev = "master";
      sha256 = "sha256-t5jRUvwiwym6f7vfKD/D0Vu1UXpxRMCLNyBbY0nZciw=";
    };
  };
in {
  programs.tmux = {
    enable = true;
    prefix = "M-a";
    baseIndex = 1;
    keyMode = "vi";
    newSession = true;
    resizeAmount = 60;
    customPaneNavigationAndResize = true;
    terminal = "screen-256color";

    plugins = [
      {
        plugin = current-pane-hostname;
        extraConfig = ''
          set -g status-right " #H | %H:%M %d-%b-%y "
        '';
      }
    ];

    extraConfig = ''
         bind C-l send-keys C-l
         bind -n C-h select-pane -L
         bind -n C-l select-pane -R
         bind -n C-k select-pane -U
         bind -n C-j select-pane -D
         bind d detach
         bind s split-window -h
         bind v split-window -v

         set -g status-style bg='#333333',fg=white
         set -g pane-active-border-style fg='#333333'
      set -g set-clipboard on
      set -g allowpassthrough on
      set -as terminal-features ',foot*:clipboard'
    '';
  };
}
