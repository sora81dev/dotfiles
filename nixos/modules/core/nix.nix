{ pkgs, ... }:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    substituters = [
      "https://meltype.cachix.org"
      "https://ros.cachix.org"
      "https://cache.nixos.org"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
      "meltype.cachix.org-1:6ebYVEN5YbzCI65/He8QbjiSzZPI7tkwni3E3kky9ao="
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
