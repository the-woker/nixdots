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
    escapeTime = 10;
    newSession = true;
    resizeAmount = 60;
    customPaneNavigationAndResize = true;
    terminal = "tmux-256color";

    plugins = [
      {
        plugin = current-pane-hostname;
        extraConfig = ''
          set -g status-right " #H | %H:%M %d-%b-%y "
        '';
      }
    ];

    extraConfig = ''
      is_vim="ps -o state= -o comm= -t '#{pane_tty}' | grep -iqE '^[^TXZ ]+ +(\\S+\\/)?\\.?g?(view|n?vim?x?)(diff)?(-wrapped)?$'"
      bind -n C-h if-shell -F '#{m:*vim*,#{pane_current_command}}' 'send-keys C-h' 'select-pane -L'
      bind -n C-j if-shell -F '#{m:*vim*,#{pane_current_command}}' 'send-keys C-j' 'select-pane -D'
      bind -n C-k if-shell -F '#{m:*vim*,#{pane_current_command}}' 'send-keys C-k' 'select-pane -U'
      bind -n C-l if-shell -F '#{m:*vim*,#{pane_current_command}}' 'send-keys C-l' 'select-pane -R'

      bind C-l send-keys C-l
      bind d detach
      bind s split-window -h
      bind v split-window -v
      bind r source-file ~/.config/tmux/tmux.conf \; display-message "Config reloaded"

      set -g status-style bg='#333333',fg=white
      set -g pane-active-border-style fg='#333333'
      set -g set-clipboard external
      set -as terminal-features ',foot*:RGB:clipboard'
      set -s extended-keys off
      set -g allow-passthrough on
      ${builtins.concatStringsSep "\n" (
        builtins.genList (
          x: let
            i = toString (x + 1);
          in "bind -n M-${i} select-window -t ${i}"
        )
        9
      )}
    '';
  };
}
