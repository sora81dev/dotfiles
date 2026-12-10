{ pkgs, ... }:
let
  sounds = "${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo";
in
{
  home.packages = with pkgs; [
    quickshell
  ];

  xdg.configFile."quickshell".force = true;
  xdg.configFile."quickshell".source = ./../../../../quickshell;

  # Low battery toast sounds (read by quickshell/battery/shell.qml)
  xdg.dataFile."quickshell-battery/sounds/warning.oga".source = "${sounds}/message-new-instant.oga";
  xdg.dataFile."quickshell-battery/sounds/critical.oga".source = "${sounds}/dialog-warning.oga";
}
