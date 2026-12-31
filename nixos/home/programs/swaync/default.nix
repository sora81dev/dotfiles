{ pkgs, ... }:
{
  home.packages = with pkgs; [
    swaynotificationcenter
    libnotify # notify-send
  ];

  xdg.configFile."swaync".force = true;
  xdg.configFile."swaync".source = ./../../../../swaync;
}
