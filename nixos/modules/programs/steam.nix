{ lib, pkgs, ... }:
let
  # vrsetup.sh refuses to finish unless getcap reports cap_sys_nice on this
  # binary. Its pkexec runs inside Steam's bwrap user namespace, where setuid
  # is ignored ("pkexec must be setuid root"), so the capability has to be
  # applied from the host. Steam updates replace the file and drop the xattr.
  vrcompositorLauncher = "/home/sora81dev/.local/share/Steam/steamapps/common/SteamVR/bin/linux64/vrcompositor-launcher";
in
{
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
        # is host-visible, host-coherent, and host-cached; ANV exposes the
        # last two as separate types, so encoder setup exits with error 499.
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

  programs.gamescope.enable = true;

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
