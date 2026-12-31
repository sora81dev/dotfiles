{ pkgs, ... }:
let
  xwayland-satellite-latest = pkgs.xwayland-satellite.overrideAttrs (old: rec {
    version = "0.8.3";
    src = pkgs.fetchFromGitHub {
      owner = "Supreeeme";
      repo = "xwayland-satellite";
      tag = "v${version}";
      hash = "sha256-eFEjCCniMCKeWU0PcZNv+tDYe08SLFPjRplyPY8OFt4=";
    };
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      name = "xwayland-satellite-${version}";
      hash = "sha256-gMGFvnbxM3hD5fmkSimaFd87GEf6BXFe/MGjoS6VNVU=";
    };
    # Scale X11 input shapes to logical coords (click-through for e.g. BongoCat)
    patches = (old.patches or [ ]) ++ [ ./patches/xwayland-satellite-scale-input-region.patch ];
  });

  # This flake's nixpkgs still ships 26.04. 26.12 adds PipeWire SHM screencast.
  niri-26-12 =
    (pkgs.niri.override {
      libdisplay-info_0_3 = pkgs.libdisplay-info;
    }).overrideAttrs
      (old: rec {
        version = "26.12";
        src = pkgs.fetchFromGitHub {
          owner = "niri-wm";
          repo = "niri";
          tag = "v${version}";
          hash = "sha256-wEZbbqNJKD1faBXwjys5UPa6My0rahSmk6VC/nAy2A0=";
        };
        cargoHash = "sha256-GlP/o9r1b2xsgH7Op26+zRV5KLZIFfyKJ64Tbe/GRT0=";
        # Pass clicks outside a window's input region through (click-through overlays, e.g. BongoCat)
        patches = (old.patches or [ ]) ++ [ ./patches/niri-input-region-click-through.patch ];
        # 26.12's unit file mentions niri in comments, so replace ExecStart only.
        postPatch = ''
          patchShebangs resources/niri-session
          substituteInPlace resources/niri.service \
            --replace-fail 'ExecStart=niri' "ExecStart=$out/bin/niri"
        '';
      });
in
{
  programs.niri.enable = true;
  programs.niri.package = niri-26-12;

  programs.xwayland.enable = true;

  environment.systemPackages = [
    # X11 compatibility for niri
    xwayland-satellite-latest
  ];
}
