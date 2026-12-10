{ inputs, ... }: {
  imports = [
    ./btop
    ./direnv
    ./discord
    ./dolphin
    ./fcitx5
    ./gazelle
    ./ghostty
    ./git
    ./latex
    ./mime-apps
    ./mpris-proxy
    ./nextcloud-client
    ./nh
    ./niri
    ./nvim
    ./obsidian
    ./quickshell
    ./rofi
    ./steam
    ./swaync
    ./thunderbird
    ./unity
    ./vscode
    ./waybar
    ./wlogout
    ./zsh
  ];

  _module.args = { inherit inputs; };
}
