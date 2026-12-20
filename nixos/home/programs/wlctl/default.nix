{ pkgs, inputs, ... }:
{
  home.packages = [
    inputs.wlctl.packages.${pkgs.system}.default
  ];
}
