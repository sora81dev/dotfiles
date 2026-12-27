{ pkgs, ... }:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      # DaVinci Resolve matches GPUs through OpenCL. Without this ICD,
      # GPUDetect reports "No matched GPUs found" even though Mesa OpenGL works.
      intel-compute-runtime
    ];
  };
}
