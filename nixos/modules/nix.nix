{ pkgs, ... }:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    substituters = [
      "https://ros.cachix.org"
      "https://cache.nixos.org"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
    ];

    trusted-users = [
      "root"
      "sora81dev"
    ];
  };

  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      libGL
      libX11
      libXext
      libXrender
      libXi
      libXtst
      libXrandr
      fontconfig
      freetype
    ];
  };
}
