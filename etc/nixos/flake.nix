
#      ███████╗██╗      █████╗ ██╗  ██╗███████╗
#      ██╔════╝██║     ██╔══██╗██║ ██╔╝██╔════╝
#      █████╗  ██║     ███████║█████╔╝ █████╗
#      ██╔══╝  ██║     ██╔══██║██╔═██╗ ██╔══╝
#      ██║     ███████╗██║  ██║██║  ██╗███████╗██╗
#      ╚═╝     ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝
#                                ███╗   ██╗██╗██╗  ██╗
#                                ████╗  ██║██║╚██╗██╔╝
#                                ██╔██╗ ██║██║ ╚███╔╝
#                                ██║╚██╗██║██║ ██╔██╗
#                                ██║ ╚████║██║██╔╝ ██╗
#                                ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝


{
  description = "Aethctl's NixOS Flake";

  # ─────────────────────────────────────────────
  # Flake inputs
  # ─────────────────────────────────────────────

  inputs = {
    # NixOS
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Ryoku
    ryoku = {
      url = "github:aethctl/Ryoku-on-NixOS/unstable-dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Spicetify
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen Browser
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Millennium
    # Keep its upstream dependency versions independent.
    millennium.url =
      "github:SteamClientHomebrew/Millennium?dir=packages/nix";

    # Thermalright LCD
    trcc-linux.url =
      "github:Lexonight1/thermalright-trcc-linux";
  };

  # ─────────────────────────────────────────────
  # NixOS configuration
  # ─────────────────────────────────────────────

  outputs = {
    nixpkgs,
    ryoku,
    spicetify-nix,
    zen-browser,
    millennium,
    trcc-linux,
    ...
  }: {
    nixosConfigurations.aethctl-nix =
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./configuration.nix

          # NixOS modules
          ryoku.nixosModules.default
          spicetify-nix.nixosModules.spicetify
          trcc-linux.nixosModules.default

          ({ pkgs, ... }: {
            # Steam integration
            nixpkgs.overlays = [
              millennium.overlays.default
            ];

            # Ryoku
            programs.ryoku.enable = true;

            # Spicetify
            programs.spicetify.enable = true;

            # Steam with Millennium
            programs.steam = {
              enable = true;
              package = pkgs.millennium-steam;
            };

            # Thermalright LCD
            programs.trcc-linux.enable = true;

            # Applications
            environment.systemPackages = [
              zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
            ];
          })
        ];
      };
  };
}

