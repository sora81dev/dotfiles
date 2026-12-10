# Host: HP OmniBook notebook
{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  networking.hostName = "hp-notebook";

  system.stateVersion = "25.11"; # Did you read the comment?
}
