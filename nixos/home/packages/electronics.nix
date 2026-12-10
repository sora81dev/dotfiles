{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Circuit Editor
    kicad

    # Breadboard Editor
    fritzing

    # CAN Analyzer
    savvycan

    # Graphical Serial Monitor with Graph
    serial-studio

    # Programming
    arduino-ide
  ];
}
