{ pkgs, ... }:
let
  cloudflare-cf = pkgs.callPackage ../../build-packages/cloudflare-cf { };
in
{
  home.packages = with pkgs; [
    tree
    ghq
    tokei

    # C / C++
    gcc
    clang-tools

    # Rust
    rustc
    cargo
    cargo-generate
    rustfmt

    # NodeJS
    nodejs
    pnpm
    bun

    # Typst
    typst

    # Cloudflare
    cloudflared
    cloudflare-cf
  ];
}
