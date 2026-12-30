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
    # nixpkgs still builds Apostrophe with Python 3.12, which cannot evaluate Sphinx 9.2.
    (apostrophe.override { python312Packages = python3Packages; })

    # Music Player
    vlc

    # Visual PDF editor
    pdfcraft

    # Browser
    firefox-devedition
    (google-chrome.override {
      commandLineArgs = "--lang=ja";
    })

    # Archive Manager
    file-roller

    # Video Editor
    kdePackages.kdenlive
    davinci-resolve

    # Network Contents Viewer
    netflix
  ];
}
