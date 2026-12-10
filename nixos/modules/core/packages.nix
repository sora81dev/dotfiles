{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    zsh
    unzip
    efibootmgr

    gnomeExtensions.kimpanel

    # Hyprland
    mako
    hyprshot
    ffmpeg
    wf-recorder
  ];
}
