{ ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      appimage-run = prev.appimage-run.override {
        extraPkgs = pkgs: [
          # AppImages that decode video via VA-API need libva in the FHS env.
          pkgs.libva
        ];
      };
    })
  ];

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
