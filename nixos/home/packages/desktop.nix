{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # 3D Modeling
    blender

    # Audio Control
    playerctl
    pwvucontrol

    # Scannar
    simple-scan

    # Text Editor
    marktext

    # Music Player
    vlc
  ];
}
