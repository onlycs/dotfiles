{
  description = "Nixy Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # cachix
    hyprland.url = "github:hyprwm/Hyprland";
    vicinae.url = "github:vicinaehq/vicinae";

    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-desktop = {
      url = "github:patrickjaja/claude-desktop-extra";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-chatgpt = {
      url = "github:csoftware-arigpt/nixos-chatgpt";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fast-nix-gc = {
      url = "github:Mic92/fast-nix-gc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    frc-nix = {
      url = "github:frc4451/frc-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gtklock-plugin-parallel-auth = {
      url = "git+https://codeberg.org/tendulkar/gtklock-plugin-parallel-auth";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    headlamp = {
      url = "github:jpowersdev/headlamp-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:AlvaroParker/helium-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lsfg-vk-flake = {
      url = "github:pabloaul/lsfg-vk-flake/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openlogi = {
      url = "github:AprilNEA/OpenLogi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # a private mirror of the defunct https://github.com/vicrodh/qbz because no better option exists
    qbz = {
      url = "git+ssh://git@codeberg.org/tendulkar/qbz.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kwindle = {
      url = "github:onlycs/vibe-kwindle";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      lsfg-vk-flake,
      fast-nix-gc,
      lanzaboote,
      openlogi,
      ...
    }:
    {
      nixosConfigurations = {
        theseus = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.nixos-hardware.nixosModules.framework-16-7040-amd
            inputs.sops-nix.nixosModules.sops
            lsfg-vk-flake.nixosModules.default
            fast-nix-gc.nixosModules.default
            lanzaboote.nixosModules.lanzaboote
            inputs.kwindle.nixosModules.default
            {
              programs.solaar.enable = true;
              programs.ydotool.enable = true;
            }
            ./modules/system/secureboot.nix
            ./overlays/overlays.nix
            ./hosts/theseus/configuration.nix
            ./home/angad/user.nix
            home-manager.nixosModules.home-manager
            {
              nix.optimise.automatic = false;
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              # A stray file at a managed path gets moved aside instead of
              # aborting the whole home activation.
              home-manager.backupFileExtension = "hm-backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.sharedModules = [
                inputs.plasma-manager.homeModules.plasma-manager
              ];
              home-manager.users.angad = import ./home/angad/home.nix;
            }
          ];
        };
      };
    };
}
