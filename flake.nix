{
  description = "NixOS sincore — Hyprland + DMS на стабильной базе";

  inputs = {
    # Стабильный канал NixOS
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # Home Manager того же релиза, что и система
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zapret: обход блокировок Discord/YouTube
    zapret-discord-youtube = {
      url = "github:kartavkun/zapret-discord-youtube";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS (Dux Modular Shell) 2.1 — в nixpkgs 26.05 лежит старая 1.4.6
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux Greeter: greetd-логин в эстетике DMS
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux Files: файловый менеджер DMS
    dux-files = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux Calendar: календарь для DMS
    dux-calendar = {
      url = "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, zapret-discord-youtube, dms, dux-greeter, dux-files, dux-calendar, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        # Система
        ./configuration.nix

        # Zapret + утилита подбора стратегий (sudo zapret-test-strategies)
        zapret-discord-youtube.nixosModules.withTestTools

        # DMS: родной модуль из upstream — версия модуля совпадает с пакетом (2.1)
        dms.nixosModules.dank-material-shell

        # Dux Greeter: greetd + экран входа в стиле DMS
        dux-greeter.nixosModules.default

        # Home Manager как модуль NixOS
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.sincore = ./home.nix;
        }
      ];
    };
  };
}
