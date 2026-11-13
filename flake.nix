{
  description = "NixOS sincore — базовая система (фундамент под Hyprland + DMS)";

  inputs = {
    # Стабильный канал NixOS
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # Home Manager того же релиза, что и система
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zapret: обход блокировок Discord/YouTube (настройки — в configuration.nix)
    zapret-discord-youtube = {
      url = "github:kartavkun/zapret-discord-youtube";
      inputs.nixpkgs.follows = "nixpkgs"; # не тянуть второй nixpkgs
    };
  };

  outputs = { self, nixpkgs, home-manager, zapret-discord-youtube, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        # Система
        ./configuration.nix

        # Zapret + утилита подбора стратегий (sudo zapret-test-strategies)
        zapret-discord-youtube.nixosModules.withTestTools

        # Home Manager как модуль NixOS
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true; # один nixpkgs на систему и пользователя
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.sincore = ./home.nix;
        }
      ];
    };
  };
}
