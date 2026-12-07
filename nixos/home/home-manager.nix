{ ... }:
{
  imports = [
    ./packages

    ./programs/dolphin
    ./programs/git
    ./programs/nvim
    ./programs/zsh
  ];

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.android_sdk.accept_license = true;
}
