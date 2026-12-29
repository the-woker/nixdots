{
  config,
  pkgs,
  lib,
  settings,
  inputs,
  ...
}: let
  cfg = settings.systemSettings.sops;
in {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];
  config = lib.mkMerge [
    {
      programs.ssh.startAgent = true;

      users.users.${settings.name} = {
        hashedPasswordFile = config.sops.secrets.passwd.path;
        isNormalUser = true;
        extraGroups = ["wheel"];

        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIui3pNHfDXv/pt+WSzWNygeG1x8/6MO9PFawurOMabC ratjerky@nixos"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAoLbNol4hpkBig0b0a1iz9PCaSsjqkcP2B0QCJVAs9o key"
        ];
      };
    }
    (lib.mkIf cfg.enable {
      systemd.user.services.add-nick-ssh-key = {
        description = "Load your SSH key on login";
        after = ["ssh-agent.service"];
        bindsTo = ["ssh-agent.service"];
        wantedBy = ["ssh-agent.service"];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          Environment = "SSH_AUTH_SOCK=%t/ssh-agent";
          ExecStartPre = "${pkgs.coreutils}/bin/test -e ${config.sops.secrets.ssh-private.path}";
          ExecStart = "${pkgs.openssh}/bin/ssh-add ${config.sops.secrets.ssh-private.path}";
        };
      };

      sops = {
        age = {
          keyFile = "/var/lib/sops-nix/key.txt";
        };
        defaultSopsFile = ../../secrets/secrets.yaml;
        secrets = {
          ssh-private = {
            owner = config.users.users.${settings.name}.name;
          };
          passwd = {
            neededForUsers = true;
          };
          "tailscale-dns" = {
            owner = settings.name;
            mode = "0400";
          };
          "vaultwarden-password" = {
            owner = settings.name;
            mode = "0400";
          };
        };
      };
    })
  ];
}
