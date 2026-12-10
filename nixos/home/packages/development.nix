{ pkgs, ... }:
let
  # Skiko (Compose Desktop) dlopens libGL.so.1, which is not on the loader path on NixOS
  idea = pkgs.symlinkJoin {
    name = "intellij-idea-wrapped";
    paths = [ pkgs.jetbrains.idea ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/intellij-idea \
        --prefix LD_LIBRARY_PATH : ${
          pkgs.lib.makeLibraryPath [
            pkgs.libGL
            pkgs.fontconfig
            pkgs.libX11
            pkgs.libXext
            pkgs.libXrender
            pkgs.libXi
            pkgs.libXtst
          ]
        }:/run/opengl-driver/lib
    '';
  };

  androidComposition = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [
      "36"
      "37"
    ];
    buildToolsVersions = [ "36.0.0" ];
    includeEmulator = false;
    includeSystemImages = false;
    includeNDK = false;
  };
  androidSdk = androidComposition.androidsdk;
in
{
  home.packages = with pkgs; [
    # Programming Editor
    idea

    # Android
    androidSdk

    # Go
    go

    # Cloudflare Workers CLI
    wrangler

    # Libraries
    libGL
    icu
    libice
  ];

  home.sessionVariables = {
    ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
  };
}
