{ inputs, pkgs, ... }:
let
  # Binary-cached Mesa 26.3.2. Nixpkgs still has 26.3.0, which hides Vulkan
  # video encode on this Arc iGPU. 26.3.2 advertises it, but its HEVC encoder
  # hangs when vrlink submits multiple slices (Mesa MR 46042, merged to main
  # and not backported to 26.3). The 64-bit driver is rebuilt with that fix.
  # steamvr-anv-mem covers the separate memory-type check.
  mesaPkgs = import inputs.mesa-nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  nixpkgs.overlays = [
    (final: prev: {
      mesa =
        if prev.stdenv.hostPlatform.isx86_64 then
          mesaPkgs.mesa.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [
              ./mesa-hevc-slices/0001-anv-fix-the-HEVC-VDEnc-walker-for-multiple-slice-seg.patch
              ./mesa-hevc-slices/0002-anv-place-HEVC-slice-segments-when-the-addresses-are.patch
              ./mesa-hevc-slices/0003-anv-expose-multiple-HEVC-slice-segments.patch
            ];
          })
        else if prev.stdenv.hostPlatform.isi686 then
          mesaPkgs.pkgsi686Linux.mesa
        else
          prev.mesa;
    })
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = [
      pkgs.intel-media-driver
      # DaVinci Resolve matches GPUs through OpenCL. Without this ICD,
      # GPUDetect reports "No matched GPUs found" even though Mesa OpenGL works.
      pkgs.intel-compute-runtime
      (pkgs.callPackage ./steamvr-anv-mem { })
    ];
  };
}
