# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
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
    ./modules/boot.nix
    ./modules/desktop-configuration.nix
    ./modules/display-manager.nix
    ./modules/fonts.nix
    ./modules/keyboard.nix
    ./modules/network.nix
    ./modules/nix.nix
    ./modules/nixpkgs.nix
    ./modules/printing.nix
    ./modules/scanner.nix
    ./modules/ssh.nix
    ./modules/udev.nix
    ./modules/users.nix
  ];

  _module.args = { inherit inputs; };

  networking.hostName = "hp-notebook";

  time.timeZone = "Asia/Tokyo";
  networking.timeServers = options.networking.timeServers.default ++ [ "ntp.nict.jp" ];

  services.xserver.exportConfiguration = true;

  system.stateVersion = "25.11"; # Did you read the comment?
}
