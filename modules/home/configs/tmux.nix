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

  session-switcher = pkgs.writeShellApplication {
    name = "tmux-session-switcher";
    runtimeInputs = with pkgs; [tmux fzf zoxide coreutils gnugrep];
    excludeShellChecks = ["SC2016"];
    text = ''
      CURRENT=$(tmux display-message -p '#S')

      SELECTION=$(
        {
          tmux list-sessions -F '#{session_name}' | grep -v "^$CURRENT$" | sed 's/^/[session] /'
          zoxide query -l | sed 's/^/[dir]     /'
        } | fzf --reverse \
                --border=rounded \
                --prompt="Switch / New > " \
                --header="Enter: switch/create | Ctrl-x: kill session" \
                --color="bg:#0d0b0c,fg:#f0eded,bg+:#850505,fg+:#f0eded,hl:#ff3b47,hl+:#ff3b47,border:#d40000,prompt:#d40000,pointer:#ff3b47,header:#b04b57" \
                --bind="ctrl-x:execute-silent(echo {} | sed 's/^\[session\] //' | xargs -r tmux kill-session)+reload(tmux list-sessions -F '#{session_name}' | grep -v '^$CURRENT$' | sed 's/^/[session] /'; zoxide query -l | sed 's/^/[dir]     /')" \
                --preview='
                  if [[ {} == "[session]"* ]]; then
                    S=$(echo {} | sed "s/^\[session\] //")
                    tmux capture-pane -ep -t "$S" 2>/dev/null || echo "No preview"
                  else
                    D=$(echo {} | sed "s/^\[dir\]     //")
                    ls -la --color=always "$D" 2>/dev/null
                  fi
                ' \
                --preview-window=right:55%:wrap
      )

      [ -z "$SELECTION" ] && exit 0

      if [[ "$SELECTION" == "[session]"* ]]; then
        TARGET="''${SELECTION#\[session\] }"
        tmux switch-client -t "$TARGET"
      else
        DIR="''${SELECTION#\[dir\]     }"
        NAME=$(basename "$DIR" | tr '.' '_')
        if ! tmux has-session -t "$NAME" 2>/dev/null; then
          tmux new-session -ds "$NAME" -c "$DIR"
        fi
        tmux switch-client -t "$NAME"
      fi
    '';
  };
  yazi-popup = pkgs.writeShellApplication {
    name = "yazi-popup";
    runtimeInputs = with pkgs; [yazi tmux coreutils];
    text = ''
      set +e
      START_DIR="$PWD"
      TMP=$(mktemp -t "yazi-cwd.XXXXXX")
      trap 'rm -f "$TMP"' EXIT

      yazi "$START_DIR" --cwd-file="$TMP"

      if [ -f "$TMP" ]; then
        CWD=$(cat "$TMP")
        if [ -n "$CWD" ] && [ "$CWD" != "$START_DIR" ]; then
          TARGET_PANE=$(tmux display-message -p '#{pane_id}')
          tmux send-keys -t "$TARGET_PANE" -l " cd $(printf '%q' "$CWD")"
          tmux send-keys -t "$TARGET_PANE" Enter
        fi
      fi
    '';
  };
in {
  home.packages = [session-switcher yazi-popup];

  programs.tmux = {
    enable = true;
    prefix = "M-a";
    baseIndex = 1;
    keyMode = "vi";
    escapeTime = 10;
    resizeAmount = 60;
    customPaneNavigationAndResize = true;
    terminal = "tmux-256color";

    plugins = [
      {
        plugin = current-pane-hostname;
      }
      {
        plugin = pkgs.tmuxPlugins.resurrect;
        extraConfig = ''
          set -g @resurrect-strategy-nvim 'session'
        '';
      }
      {
        plugin = pkgs.tmuxPlugins.continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
        '';
      }
    ];

    extraConfig = ''
      set -g mouse on
      set -g renumber-windows on
      set -g detach-on-destroy off
      set -g set-clipboard on
      set -as terminal-features ',foot*:RGB:clipboard,xterm-ghostty:RGB:clipboard,xterm-256color:RGB:clipboard'
      set -s extended-keys off
      set -g allow-passthrough on
      set-window-option -g mode-keys vi

      bind-key -T copy-mode-vi v send-keys -X begin-selection
      bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
      bind-key -T copy-mode-vi y if-shell '[ -n "$WAYLAND_DISPLAY" ]' \
        'send-keys -X copy-pipe-and-cancel "${pkgs.wl-clipboard}/bin/wl-copy >/dev/null 2>&1"' \
        'send-keys -X copy-selection-and-cancel'
      unbind -T copy-mode-vi MouseDragEnd1Pane

      is_vim="ps -o state= -o comm= -t '#{pane_tty}' | grep -iqE '^[^TXZ ]+ +(\\S+\\/)?\\.?g?(view|n?vim?x?)(diff)?(-wrapped)?$'"
      bind -n C-h if-shell "$is_vim" "send-keys C-h" "select-pane -L"
      bind -n C-j if-shell "$is_vim" "send-keys C-j" "select-pane -D"
      bind -n C-k if-shell "$is_vim" "send-keys C-k" "select-pane -U"
      bind -n C-l if-shell "$is_vim" "send-keys C-l" "select-pane -R"
      bind C-l send-keys C-l

      bind d detach
      bind s split-window -h -c "#{pane_current_path}"
      bind v split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
      bind r source-file ~/.config/tmux/tmux.conf \; display-message "Config reloaded"

      bind f display-popup -E -w 80% -h 75% -s "bg=#0d0b0c,fg=#f0eded" -S "bg=#0d0b0c,fg=#d40000" -T " Sessions & Projects " "${session-switcher}/bin/tmux-session-switcher"

      bind y display-popup -E -w 85% -h 85% -d "#{pane_current_path}" -s "bg=#0d0b0c,fg=#f0eded" -S "bg=#0d0b0c,fg=#d40000" -T " Yazi " "${yazi-popup}/bin/yazi-popup"

      bind p if-shell -F '#{==:#{session_name},scratch}' 'detach-client' 'display-popup -E -w 80% -h 80% -d "#{pane_current_path}" -s "bg=#0d0b0c,fg=#f0eded" -S "bg=#0d0b0c,fg=#d40000" -T " Scratchpad " "TMUX= tmux new-session -A -s scratch"'

      bind g display-popup -E -w 85% -h 85% -d "#{pane_current_path}" -s "bg=#0d0b0c,fg=#f0eded" -S "bg=#0d0b0c,fg=#d40000" -T " Git " "command -v lazygit >/dev/null && lazygit || zsh -ic 'git status; exec zsh'"

      set -g status-position top
      set -g status-interval 5
      set -g status-style "bg=#0d0b0c,fg=#f0eded"
      set -g status-left-length 40
      set -g status-right-length 60

      set -g status-left "#{?client_prefix,#[bg=#ff3b47#,fg=#09090b#,bold],#[bg=#d40000#,fg=#09090b#,bold]}  #S #[bg=#0d0b0c] "

      set -g window-status-separator " "
      set -g window-status-format "#[bg=#161213,fg=#b04b57] #I:#W "
      set -g window-status-current-format "#[bg=#850505,fg=#f0eded,bold] #I:#W#{?window_zoomed_flag, [Z],} "

      set -g status-right "#[bg=#161213,fg=#ff3b47] #H #[bg=#221b1d,fg=#f0eded] %H:%M #[bg=#d40000,fg=#09090b,bold] %d-%b "

      set -g pane-border-style "fg=#221b1d"
      set -g pane-active-border-style "fg=#d40000"
      set -g popup-style "bg=#0d0b0c,fg=#f0eded"
      set -g popup-border-style "bg=#0d0b0c,fg=#d40000"
      set -g popup-border-lines rounded
      set -g message-style "bg=#850505,fg=#f0eded,bold"
      set -g mode-style "bg=#850505,fg=#f0eded,bold"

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
