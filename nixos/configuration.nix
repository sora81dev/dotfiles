# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  pkgs,
  options,
  inputs,
  ...
}:

{
  imports = [
    ./modules/packages
    ./modules/programs

    ./modules/audio.nix
    ./modules/bluetooth.nix
    ./modules/network.nix
    ./modules/desktop-configuration.nix
    ./modules/display-manager.nix
    ./modules/fonts.nix
    ./modules/keyboard.nix
    ./modules/printing.nix
    ./modules/nixpkgs.nix
  ];

  _module.args = { inherit inputs; };

  # boot.loader.systemd-boot.enable = true;
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      libGL
      libX11
      libXext
      libXrender
      libXi
      libXtst
      libXrandr
      fontconfig
      freetype
    ];
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    substituters = [
      "https://ros.cachix.org"
      "https://cache.nixos.org"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
    ];

    trusted-users = [
      "root"
      "sora81dev"
    ];
  };

  boot.loader = {
    systemd-boot.enable = false;

    efi = {
      canTouchEfiVariables = true;
    };

    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true;
    };
  };

  networking.hostName = "hp-notebook";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Tokyo";
  networking.timeServers = options.networking.timeServers.default ++ [ "ntp.nict.jp" ];

  users.users.sora81dev = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "cdrom"
      "docker"
      "wheel"
      "networkmanager"
      "video"
      "input"
      "scanner"
      "lp"
      "plugdev"
    ];
  };
  users.groups.plugdev = { };

  # ----------
  # Scanner
  # ----------
  hardware.sane.enable = true;

  hardware.sane.extraBackends = [
    pkgs.sane-airscan
  ];

  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  users.groups.plugdev = { };
  services.udev.packages = with pkgs; [
    sane-airscan
    platformio-core.udev
    openocd
    qmk
    qmk-udev-rules
    qmk_hid
    via
    vial

    (pkgs.writeTextFile {
      name = "openocd-udev-rules";
      destination = "/etc/udev/rules.d/60-openocd.rules";
      text = builtins.readFile ./../hardware/60-openocd.rules;
    })
  ];

  users.groups.plugdev = { };

  # programs.hyprland = {
  #   enable = true;
  #   withUWSM = true;
  #   xwayland.enable = true;
  # };

  # Enable Removable Media
  # https://wiki.nixos.org/wiki/USB_storage_devices
  services.udisks2.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    openFirewall = false;

    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Allow SSH only over Tailscale
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];

  services.xserver.exportConfiguration = true;

  system.stateVersion = "25.11"; # Did you read the comment?
}
