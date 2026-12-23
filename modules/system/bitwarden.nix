{
  settings,
  config,
  pkgs,
  lib,
  ...
}: let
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

  rbw-unlock = pkgs.writeShellApplication {
    name = "rbw-unlock";
    runtimeInputs = with pkgs; [coreutils rbw];
    text = ''
            CONFIG_FILE="$HOME/.config/rbw/config.json"
            PASS=$(tr -d '\r\n' < /run/secrets/bitwarden/password)

            TMP_PINENTRY=$(mktemp -p /dev/shm)
            ORIG_LINK=""
            if [ -L "$CONFIG_FILE" ]; then
              ORIG_LINK=$(readlink "$CONFIG_FILE")
            fi

            cleanup() {
              rm -f "$TMP_PINENTRY"
              if [ -n "$ORIG_LINK" ]; then
                ln -sfn "$ORIG_LINK" "$CONFIG_FILE"
              fi
            }
            trap cleanup EXIT

            cat << EOF > "$TMP_PINENTRY"
      #!/bin/sh
      echo "OK Pleased to meet you"
      while read -r cmd rest; do
        case "\$cmd" in
          GETPIN) printf "D %s\nOK\n" "$PASS" ;;
          BYE) echo "OK"; exit 0 ;;
          *) echo "OK" ;;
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
            rbw unlock
    '';
  };
in {
  environment.systemPackages = with pkgs; [
    rbw-sops-register
    bitwarden-desktop
    rofi-rbw-wayland
    rbw
    rbw-unlock
  ];

  sops = {
    secrets = {
      "bitwarden/password" = {
        owner = settings.name;
      };
      "bitwarden/email" = {
        owner = settings.name;
      };
      "bitwarden/client_id" = {
        owner = settings.name;
      };
      "bitwarden/client_secret" = {
        owner = settings.name;
      };
    };

    templates."rbw-config.json" = {
      owner = settings.name;
      path = "/home/${settings.name}/.config/rbw/config.json";
      content = builtins.toJSON {
        email = config.sops.placeholder."bitwarden/email";
        base_url = null;
        identity_url = null;
        ui_url = null;
        notifications_url = null;
        lock_timeout = 3600;
        sync_interval = 3600;
        pinentry = "${pkgs.pinentry-rofi}/bin/pinentry-rofi";
        client_cert_path = null;
      };
    };
  };
}
