{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    zsh
    unzip
    efibootmgr

    # Screen recording
    ffmpeg
    wf-recorder
  ];
}
