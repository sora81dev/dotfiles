{ pkgs, ... }:
{
  # Lets GameMode switch the laptop to the performance platform profile
  # while a game is running, then restore the previous profile on exit.
  services.power-profiles-daemon.enable = true;

  programs.gamemode = {
    enable = true;
    settings.general = {
      renice = 10;
      desiredgov = "performance";
      igpu_power_threshold = -1;
    };
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    extraPackages = [
      # BongoCat libGlobalKeyHook.so (XRecord + evdev)
      pkgs.libxtst
      # Cities: Skylines (Unity 5): scans /usr/share/fonts with a TrueType-only
      # FreeType (no CFF, so Noto CJK is unreadable) and falls back to
      # "TakaoGothic" by name for Japanese glyphs.
      pkgs.takao
    ];
  };

  # Nested on niri, gamescope's Wayland backend exports cursor-sized
  # buffers with I915_FORMAT_MOD_4_TILED_MTL_RC_CCS_CC (stride 512).
  # Smithay treats that as out of bounds (stride * height past the BO)
  # and kills the client, so the session dies as soon as a cursor is set.
  # Implicit modifiers allocate a linear BO that passes the check.
  # The override is Lua, and 0 is truthy there, so the value is `false`.
  programs.gamescope = {
    enable = true;
    env.gamescope_wayland_use_modifiers = "false";
  };

  environment.systemPackages = with pkgs; [
    vulkan-tools
  ];
}
