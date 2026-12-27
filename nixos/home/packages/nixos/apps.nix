{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    # Browser
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    chromium

    # File manager
    cosmic-files

    # Keyboard firmware configurator
    via
    vial

    # Color picker
    eyedropper

    # Raspberry Pi image writer
    rpi-imager

    # Windows compatibility
    wineWow64Packages.stable
    bottles
  ];
}
