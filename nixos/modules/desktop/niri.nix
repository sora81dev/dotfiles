{ pkgs, ... }:
let
  xwayland-satellite-latest = pkgs.xwayland-satellite.overrideAttrs (old: rec {
    version = "0.8.3";
    src = pkgs.fetchFromGitHub {
      owner = "Supreeeme";
      repo = "xwayland-satellite";
      tag = "v${version}";
      hash = "sha256-eFEjCCniMCKeWU0PcZNv+tDYe08SLFPjRplyPY8OFt4=";
    };
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      name = "xwayland-satellite-${version}";
      hash = "sha256-gMGFvnbxM3hD5fmkSimaFd87GEf6BXFe/MGjoS6VNVU=";
    };
    # Scale X11 input shapes to logical coords (click-through for e.g. BongoCat)
    patches = (old.patches or [ ]) ++ [ ./patches/xwayland-satellite-scale-input-region.patch ];
  });
in
{
  programs.niri.enable = true;
  # Pass clicks outside a window's input region through (click-through overlays, e.g. BongoCat)
  programs.niri.package = pkgs.niri.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patches/niri-input-region-click-through.patch ];
  });

  programs.xwayland.enable = true;

  # Niri does not start an XDG autostart polkit agent. SteamVR's vrsetup.sh
  # uses pkexec to grant CAP_SYS_NICE to vrcompositor-launcher.
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit authentication agent";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  environment.systemPackages = [
    # X11 compatibility for niri
    xwayland-satellite-latest
  ];
}
