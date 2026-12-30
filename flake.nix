{
  description = "NixOS + Home Manager + Dwl";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    newp.url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/newp";

    fibpass = {
      url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/fibpass";
    };

    quad.url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/quad";
    nvim.url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/nvim.git";
    fetch.url = "github:areofyl/fetch";
    nu.url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/nu";
    cproj.url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/c";
    grub = {
      url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/grub-theme";
      flake = false;
    };
    veila = {
      url = "github:naurissteins/Veila";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    bbport = {
      url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/bbport";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jellyfin-theme = {
      url = "git+https://desktop.tailda839b.ts.net:8448/ratjerky/jellyfin-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {nixpkgs, ...} @ inputs: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
    };
    lib = inputs.nixpkgs.lib;
    mkHost = host: disks:
      lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs disks;
          settings = import ./hosts/${host}/settings.nix;
        };
        modules = [
          ./hosts/${host}
          inputs.home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {
                inherit inputs;
                settings = import ./hosts/${host}/settings.nix;
              };
              users.ratjerky = {
                imports = [
                  inputs.sops-nix.homeManagerModules.sops
                  ./modules/home/home.nix
                ];
              };
            };
          }
        ];
      };
    mkHome = host: let
      settings = import ./hosts/${host}/settings.nix;
      homePkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          (final: _prev: {
            unstable = import inputs.nixpkgs-unstable {
              system = final.stdenv.hostPlatform.system;
              config.allowUnfree = true;
            };
          })
        ];
      };
    in
      (import ./modules/home {
        inherit inputs settings;
        pkgs = homePkgs;
      }).${
        settings.name
      };
  in {
    nixosConfigurations = {
      desktop = mkHost "desktop" ["/dev/nvme0n1"];
      thinkpad = mkHost "thinkpad" ["/dev/nvme0n1"];

      iso = lib.nixosSystem {
        inherit system;
        modules = [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          ({pkgs, ...}: let
            install-nix = pkgs.writeShellApplication {
              name = "install-nix";
              runtimeInputs = [pkgs.disko];
              text = ''
                sudo disko-install \
                  --flake "/root/nixdots#''${1:-desktop}" \
                  --disk main /dev/nvme0n1 \
                  --extra-files /var/lib/sops-nix/key.txt /var/lib/sops-nix/key.txt \
                  --extra-files /var/lib/sops-nix/key.txt /home/ratjerky/.config/sops/age/key.txt
              '';
            };
          in {
            nix.settings.experimental-features = ["nix-command" "flakes"];

            environment.systemPackages = with pkgs; [
              git
              install-nix
              neovim
            ];

            isoImage.contents = [
              {
                source = lib.cleanSource ./.;
                target = "/nixdots";
              }
              {
                source = /var/lib/sops-nix/key.txt;
                target = "/sops/key.txt";
              }
            ];

            systemd.services.setup-installer-files = {
              description = "Copy nixdots and age key to live environment";
              wantedBy = ["multi-user.target"];
              serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
              };
              script = ''
                mkdir -p /root/nixdots /var/lib/sops-nix
                cp -r /iso/nixdots/. /root/nixdots/
                cp /iso/sops/key.txt /var/lib/sops-nix/key.txt
                chmod 600 /var/lib/sops-nix/key.txt
              '';
            };
          })
        ];
      };
    };

    homeConfigurations = {
      "ratjerky@desktop" = mkHome "desktop";
      "ratjerky@thinkpad" = mkHome "thinkpad";
    };
  };
}
