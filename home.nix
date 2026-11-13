# Пользовательская конфигурация (Home Manager).
# Конфиг Hyprland здесь НЕ декларируем: им управляет DMS (dms setup + настройки),
# иначе файлы стали бы read-only и настройки DMS сломались бы.

{ pkgs, ... }:

{
  home.username = "sincore";
  home.homeDirectory = "/home/sincore";

  # Версия релиза, на котором HM был установлен. НЕ менять (от system.stateVersion не зависит).
  home.stateVersion = "26.05";

  # ─── Zsh + Oh My Zsh ─────────────────────────────────────────
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" "sudo" "colored-man-pages" "history" "extract" ];
    };

    history.size = 10000;

    shellAliases = {
      # Конфиги
      conf = "sudo micro /etc/nixos/configuration.nix";
      catconf = "sudo cat /etc/nixos/configuration.nix";
      flake = "sudo micro /etc/nixos/flake.nix";
      catflake = "sudo cat /etc/nixos/flake.nix";
      home-m = "sudo micro /etc/nixos/home.nix";
      cathome = "sudo cat /etc/nixos/home.nix";
      # Обслуживание системы
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      flake-update = "sudo nix flake update --flake /etc/nixos";
      cleanup = "sudo nix-collect-garbage -d";
      # Cloudflare WARP
      warpc = "warp-cli connect";
      warpd = "warp-cli disconnect";
      warps = "warp-cli status";
      ll = "ls -l";
    };
  };

  # ─── Git ─────────────────────────────────────────────────────
  programs.git = {
    enable = true;
    settings = {
      user.name = "ShadowFrost05";
      user.email = "boggov3006@gmail.com";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      alias = {
        ci = "commit";
        co = "checkout";
        s = "status";
      };
      # Credential-helper для GitHub: токен берётся из gh (~/.config/gh),
      # а сам helper задекларирован здесь — не нужно писать в read-only конфиг
      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
    };
  };

  # ─── Курсор ──────────────────────────────────────────────────
  home.pointerCursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # ─── GTK-тема, иконки, шрифт ─────────────────────────────────
  gtk = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3"; # DMS сделает user-копию и перекрасит под обои
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    font = {
      name = "Inter";
      size = 11;
    };
  };

  # ─── Приложения пользователя ─────────────────────────────────
  home.packages = with pkgs; [
    vivaldi
    vesktop # Discord с Vencord: качается с GitHub, а не с заблокированного CDN
    ghostty # терминал; пакетом, а не programs.ghostty — чтобы DMS красил его через matugen
    heroic
    qbittorrent
    libreoffice-fresh
    gh
    cava
    mangohud
    protontricks # winetricks для Proton-префиксов Steam
  ];
}
