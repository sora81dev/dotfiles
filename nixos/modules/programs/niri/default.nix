{ pkgs, ... }:
{
  programs.niri.enable = true;
  # Pass clicks outside a window's input region through (click-through overlays, e.g. BongoCat)
  programs.niri.package = pkgs.niri.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../../patches/niri-input-region-click-through.patch ];
  });
}
