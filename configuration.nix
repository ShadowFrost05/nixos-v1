# Системная конфигурация NixOS.
# Справка: man configuration.nix, https://search.nixos.org/options

{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  # Проприетарные пакеты: NVIDIA, Steam, Discord и т.д.
  nixpkgs.config.allowUnfree = true;

  # ─── Загрузчик ───────────────────────────────────────────────
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10; # не раздувать меню старыми генерациями
      # Windows на отдельном диске (efiDeviceHandle найден через EDK2 UEFI Shell;
      # может измениться при переразметке дисков)
      windows.windows = {
        title = "Windows 11";
        efiDeviceHandle = "HD1b";
        sortKey = "y_windows";
      };
    };
    efi.canTouchEfiVariables = true;
  };

  # Стандартное ядро канала (в 26.05 — 6.18): актуальный драйвер NVIDIA
  # собирается с ним без проблем, пины и legacy больше не нужны
  boot.kernelPackages = pkgs.linuxPackages;

  # ─── Сеть ────────────────────────────────────────────────────
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # ─── Локализация ─────────────────────────────────────────────
  time.timeZone = "Europe/Ulyanovsk";
  i18n.defaultLocale = "ru_RU.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ru_RU.UTF-8";
    LC_IDENTIFICATION = "ru_RU.UTF-8";
    LC_MEASUREMENT = "ru_RU.UTF-8";
    LC_MONETARY = "ru_RU.UTF-8";
    LC_NAME = "ru_RU.UTF-8";
    LC_NUMERIC = "ru_RU.UTF-8";
    LC_PAPER = "ru_RU.UTF-8";
    LC_TELEPHONE = "ru_RU.UTF-8";
    LC_TIME = "ru_RU.UTF-8";
  };

  # ─── Графика: NVIDIA RTX 2060 Super (Turing) ─────────────────
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # 32-битные библиотеки для Steam/Proton
    extraPackages = [ pkgs.nvidia-vaapi-driver ]; # VA-API: аппаратное декодирование видео
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true; # обязательно для Wayland
    open = true;               # открытые модули ядра: рекомендуются для Turing,
                               # а с ветки 590 проприетарных модулей больше нет
    nvidiaSettings = true;
    powerManagement.enable = false; # энергосбережение GPU актуально для ноутбуков
    # package не задаём — по умолчанию nvidiaPackages.stable (актуальная ветка)
  };

  # ─── Рабочий стол ────────────────────────────────────────────
  # Логин: Dux Greeter (greetd) вместо GDM
  services.displayManager.gdm.enable = false;
  programs.dms-greeter = {
    enable = true;
    compositor.name = "hyprland"; # сессия по умолчанию
  };
  
  # GNOME остаётся как запасная сессия
  services.desktopManager.gnome.enable = true;
  services.xserver.xkb.layout = "us";

  # Hyprland из nixpkgs (с 0.55 конфиг в Lua: ~/.config/hypr/hyprland.lua)
  programs.hyprland = {
    enable = true;
    withUWSM = true; # сессия через UWSM: корректный graphical-session.target для systemd
  };

  # DMS (Dux Modular Shell) 2.1 — модуль подключён во flake.nix
  # Бар, лаунчер, уведомления, локскрин, polkit-агент, темы из обоев
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true; # автостарт dms.service вместе с графической сессией
    # matugen, dgop, cava, khal, wtype — подтягиваются модулем по умолчанию
  };

  # Поиск файлов для лаунчера DMS
  programs.dsearch.enable = true;

  # Переменные сессии: Wayland для Electron/Chromium, NVIDIA, Qt-темы под DMS
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct"; # для nvidia-vaapi-driver
    QT_QPA_PLATFORM = "wayland";
    QT_QPA_PLATFORMTHEME = "gtk3";
    QT_QPA_PLATFORMTHEME_QT6 = "gtk3";
  };

  # Hyprland/uwsm выставляет XDG_MENU_PREFIX=hyprland-, но upstream не поставляет
  # файл меню под этим именем — KDE/Qt-приложения не могут построить дерево меню.
  # Подсовываем готовый menu-файл из gnome-menus под нужным именем.
  environment.etc."xdg/menus/hyprland-applications.menu".source =
    "${pkgs.gnome-menus}/etc/xdg/menus/gnome-applications.menu";

  # ─── Звук (PipeWire) ─────────────────────────────────────────
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ─── Пользователь ────────────────────────────────────────────
  users.users.sincore = {
    isNormalUser = true;
    description = "Sincore";
    shell = pkgs.zsh; # пользовательская настройка zsh — в home.nix
    extraGroups = [ "wheel" "networkmanager" "podman" "gamemode" ];
    autoSubUidGidRange = true; # subuid/subgid для rootless Podman
  };

  # ─── Программы ───────────────────────────────────────────────
  programs.zsh.enable = true; # системная часть zsh
  programs.firefox.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Модуль сам создаёт группу gamemode, включает renice и D-Bus-активацию демона
  programs.gamemode.enable = true;

  # ─── Сервисы ─────────────────────────────────────────────────
  services.printing.enable = true;
  services.flatpak.enable = true; # сам Flatpak; приложения ставим вручную (flatpak install)
  services.cloudflare-warp.enable = true;

  services.zapret-discord-youtube = {
    enable = true;
    configName = "general(ALT)";
    gameFilter = "null"; # "null" | "all" | "tcp" | "udp"
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;        # алиас docker → podman
    dockerSocket.enable = true; # /run/docker.sock для distrobox и прочих Docker-инструментов
  };

  # ─── Шрифты ──────────────────────────────────────────────────
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono # терминал + иконки
    inter                     # UI-шрифт DMS
    material-symbols          # иконки бара и виджетов DMS
  ];

  # ─── Системные пакеты (приложения пользователя — в home.nix) ─
  environment.systemPackages = with pkgs; [
    vim
    micro
    wget
    curl
    git
    unzip
    btop
    fastfetch
    distrobox
    adw-gtk3 # динамическое GTK3-темизирование под цвета обоев (matugen)
    # GNOME-утилиты — уберём вместе с GNOME
    gnome-tweaks
    gnome-extension-manager
    ptyxis
  ];

  # ─── Обслуживание Nix ────────────────────────────────────────
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "@wheel" ]; # доверенные кэши без sudo
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Версия релиза, на котором система была установлена. НЕ менять при обновлениях.
  system.stateVersion = "26.05";
}
