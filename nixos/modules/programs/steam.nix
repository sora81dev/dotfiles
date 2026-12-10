{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    # BongoCat libGlobalKeyHook.so (XRecord + evdev)
    extraPackages = [ pkgs.libxtst ];
  };

  programs.gamescope.enable = true;
}
