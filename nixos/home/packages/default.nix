# Shared by NixOS and standalone Home Manager.
# NixOS-only lists (toolchains.nix, ai.nix) are imported from ../nixos.nix.
{
  imports = [
    ./cli.nix
    ./desktop.nix
    ./development.nix
    ./electronics.nix
  ];
}
