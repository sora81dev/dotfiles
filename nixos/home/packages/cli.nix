{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # check filetype
    file

    # convert file encoding
    nkf

    # check usb device
    usbutils

    # convert image
    imagemagick

    # view and configure network settings
    iw

    # view network traffic with graph
    nload

    # Create zip
    zip

    # grep for JSON
    jq

    # System Information
    fastfetch

    # Cloud Storage Service
    immich-cli

    # Disk / partition tools
    ntfs3g
    parted

    # PDF
    pdftk

    # cat command with syntax highlighting
    bat
  ];
}
