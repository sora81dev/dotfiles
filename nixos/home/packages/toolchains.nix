{ pkgs, ... }:
{
  home.packages = with pkgs; [
    tree
    ghq
    tokei

    # C / C++
    gcc
    clang-tools

    # Embedded
    platformio

    # Rust
    rustc
    cargo
    cargo-generate
    rustfmt

    # NodeJS
    nodejs
    pnpm
    bun

    # Cloudflare Tunnel
    cloudflared
  ];
}
