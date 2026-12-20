{ lib, pkgs, ... }:
let
  # vrsetup.sh refuses to finish unless getcap reports cap_sys_nice on this
  # binary. Its pkexec runs inside Steam's bwrap user namespace, where setuid
  # is ignored ("pkexec must be setuid root"), so the capability has to be
  # applied from the host. Steam updates replace the file and drop the xattr.
  vrcompositorLauncher = "/home/sora81dev/.local/share/Steam/steamapps/common/SteamVR/bin/linux64/vrcompositor-launcher";
in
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
    # vrsetup.sh relaunches under the scout runtime, which prepends its own
    # GTK2 zenity and then clears LD_LIBRARY_PATH. That dialog dies with
    # "libgtk-x11-2.0.so.0: cannot open shared object file", so the
    # CAP_SYS_NICE prompt never appears and SteamVR reports setup incomplete.
    # SYSTEM_ZENITY must already be set or scout's run.sh overwrites STEAM_ZENITY.
    package = pkgs.steam.override {
      extraEnv = {
        STEAM_ZENITY = "${pkgs.zenity}/bin/zenity";
        SYSTEM_ZENITY = "${pkgs.zenity}/bin/zenity";
        # Mesa ANV hides Vulkan video encode unless this is set. vrlink then
        # rejects the Arc iGPU: "does not seem to support Vulkan Video" /
        # "No available Vulkan video device reported support for HEVC encoding".
        # With it, Mesa 26.3 on this ARL GPU advertises VK_KHR_video_encode_h265.
        ANV_DEBUG = "video-encode";
        # Enables VK_LAYER_STEAMVR_ANV_MEM. vrlink requires a memory type that
        # is host-visible, host-coherent, and host-cached; ANV on i915 exposes
        # the last two as separate types, so encoder setup exits with error 499.
        # The layer only rewrites memory flags inside SteamVR processes.
        # DXVK would otherwise upload textures through that type without
        # flushing, and games sample garbage.
        STEAMVR_ANV_MEM = "1";
      };
    };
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

  # PathChanged only. PathExists retriggers whenever setcap updates the
  # xattr, and that loop hits the start limit during activation.
  systemd.paths.steamvr-cap-sys-nice = {
    wantedBy = [ "multi-user.target" ];
    description = "Watch SteamVR vrcompositor-launcher for CAP_SYS_NICE";
    pathConfig.PathChanged = vrcompositorLauncher;
  };

  systemd.services.steamvr-cap-sys-nice = {
    description = "Grant CAP_SYS_NICE to SteamVR vrcompositor-launcher";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "steamvr-setcap" ''
        bin=${lib.escapeShellArg vrcompositorLauncher}
        if [ ! -e "$bin" ]; then
          exit 0
        fi
        if ${pkgs.libcap}/bin/getcap "$bin" | grep -q cap_sys_nice; then
          exit 0
        fi
        ${pkgs.libcap}/bin/setcap CAP_SYS_NICE=eip "$bin"
      '';
    };
  };
}
