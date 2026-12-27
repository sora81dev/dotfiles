{ inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.meltype.overlays.default
    (final: prev: {
      platformio-core = final.callPackage ./platformio-core.nix { };

      # nixos-unstable still builds gnustep-base without the Clang 23 patches
      # from nixpkgs#607236. Bottles pulls this in through unar/patool.
      gnustep-base = prev.gnustep-base.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          # https://github.com/gnustep/libs-base/issues/589
          (final.fetchpatch {
            url = "https://github.com/gnustep/libs-base/commit/bace6f54fd5fb882cb3adc79c87cc82d5c6d9c70.patch";
            hash = "sha256-+dYOpMulyB2A4O2yILrE0EhrerEmhmN1jY4xwgdxcYo=";
          })
          # https://github.com/gnustep/libs-base/issues/809
          (final.fetchpatch {
            url = "https://github.com/gnustep/libs-base/commit/4a61eee44f537e5f83f68d447c29a6e5b6e40fdc.patch";
            hash = "sha256-f3v4JxHnUnIoyfecXx4B051OKyWXLLpHrUZbP9N4WYI=";
          })
        ];
      });
    })
  ];

  nixpkgs.config = {
    allowUnfree = true;
    android_sdk.accept_license = true;
  };
}
