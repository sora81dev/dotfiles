{ pkgs, inputs, ... }:
{
  home.packages = [
    inputs.wlctl.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
