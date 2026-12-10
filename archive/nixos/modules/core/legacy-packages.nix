# Archived from nixos/modules/core/packages.nix (Hyprland / GNOME era, unused on Niri)
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    gnomeExtensions.kimpanel

    # Hyprland
    mako
    hyprshot
  ];
}
