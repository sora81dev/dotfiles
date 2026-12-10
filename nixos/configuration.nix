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
    ./modules
  ];

  _module.args = { inherit inputs; };

  networking.hostName = "hp-notebook";

  time.timeZone = "Asia/Tokyo";
  networking.timeServers = options.networking.timeServers.default ++ [ "ntp.nict.jp" ];

  system.stateVersion = "25.11"; # Did you read the comment?
}
