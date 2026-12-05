    if [ "$(tty)" = /dev/tty1 ]; then
      export WLR_EGL_NO_MODIFIERS=1
      dwl -s 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=dwl && systemctl --user start graphical-session.target && systemctl --user restart veilad.service veila.service && veila lock --wait-ready'
      systemctl --user stop graphical-session.target veila.service veilad.service
    fi
