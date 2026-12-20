{ pkgs, ... }:
{
  users.users.sora81dev = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "cdrom"
      "docker"
      "dialout"
      "wheel"
      "networkmanager"
      "video"
      "input"
      "scanner"
      "lp"
      "plugdev"
      "gamemode"
    ];
  };
  users.groups.plugdev = { };

  programs.zsh.enable = true;
}
