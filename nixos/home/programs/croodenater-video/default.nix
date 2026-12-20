{ config, pkgs, ... }:
let
  appImage = "${config.home.homeDirectory}/Applications/CroodenaterVideo/CroodenaterVideo-linux-x86_64-1.3.1.AppImage";

  # The AppImage bundles Ubuntu libgbm, which looks for dri_gbm.so under
  # /usr/lib/x86_64-linux-gnu/gbm. Point it at the NixOS Mesa backend.
  croodenaterVideo = pkgs.writeShellApplication {
    name = "croodenater-video";
    runtimeInputs = [ pkgs.appimage-run ];
    text = ''
      export GBM_BACKENDS_PATH="/run/opengl-driver/lib/gbm''${GBM_BACKENDS_PATH:+:$GBM_BACKENDS_PATH}"
      export LIBVA_DRIVER_NAME="''${LIBVA_DRIVER_NAME:-iHD}"
      export LIBVA_DRIVERS_PATH="/run/opengl-driver/lib/dri''${LIBVA_DRIVERS_PATH:+:$LIBVA_DRIVERS_PATH}"
      exec appimage-run ${pkgs.lib.escapeShellArg appImage} "$@"
    '';
  };
in
{
  home.packages = [ croodenaterVideo ];

  xdg.desktopEntries.croodenater-video = {
    name = "Croodenater Video";
    comment = "Video editor from Croodenater";
    exec = "${croodenaterVideo}/bin/croodenater-video";
    icon = ./croodenater-video.png;
    categories = [
      "AudioVideo"
      "Video"
      "AudioVideoEditing"
    ];
    terminal = false;
  };
}
