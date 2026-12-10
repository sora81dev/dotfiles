{ ... }:
{
  imports = [
    ./cloudflare-warp.nix
    ./networking.nix
    ./ssh.nix
    ./tailscale.nix
  ];
}
