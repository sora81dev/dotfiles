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
    apostrophe

    # Music Player
    vlc

    # Visual PDF editor
    pdfcraft

    # Browser
    firefox-devedition

    # Archive Manager
    file-roller

    # Video Editor
    kdePackages.kdenlive
    davinci-resolve

    # Network Contents Viewer
    netflix
  ];
}
