{ pkgs, ... }:
{
  home.packages = with pkgs; [
    osu-lazer-bin

    # Minecraft
    prismlauncher
    temurin-bin-17
  ];
}
