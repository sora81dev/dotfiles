{ pkgs, ... }:
{
  services.xserver.enable = true;
  services.xserver.exportConfiguration = true;

  environment.systemPackages = with pkgs; [
    # Top Infobar
    waybar

    # Wallpaper
    hyprpaper

    # Quick Insert NerdFonts
    rofimoji
    wl-clipboard

    # Control Brightess with CLI
    brightnessctl
  ];

  # Trash / removable / network mounts for file managers
  services.gvfs.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };
}
