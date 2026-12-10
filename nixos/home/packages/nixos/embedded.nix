{ pkgs, ... }:
let
  stm32cubeide = pkgs.callPackage ../../build-packages/stm32cubeide.nix { };
in
{
  home.packages = with pkgs; [
    platformio

    # STM32
    stm32cubemx
    stm32cubeide

    # Debugging (nvim-dap)
    gdb # Multi-arch gdb with Python (`gdb -i dap`)
    openocd
    probe-rs-tools
  ];
}
