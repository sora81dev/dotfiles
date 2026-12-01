{ lib, pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    # BongoCat libGlobalKeyHook.so (XRecord + evdev)
    extraPackages = [ pkgs.libxtst ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  programs.gamescope.enable = true;
}
