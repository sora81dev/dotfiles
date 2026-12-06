{ pkgs }:

pkgs.stdenv.mkDerivation rec {
  pname = "kotlin-lsp";
  version = "271.3588.0";

  src = pkgs.fetchurl {
    url = "https://download.jetbrains.com/language-server/kotlin-server/${version}/kotlin-server-${version}.tar.gz";
    hash = "sha256-AjLPlZ/1nhOMfOLoZlAYykYiytEIjWOqcn5bT2znNxc=";
  };

  nativeBuildInputs = [
    pkgs.autoPatchelfHook
    pkgs.makeWrapper
  ];

  buildInputs = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    freetype
    fontconfig
    alsa-lib
    libx11
    libxext
    libxi
    libxrender
    libxtst
    wayland
  ];

  # The bundled JBR links against optional GUI libraries the language server never loads.
  autoPatchelfIgnoreMissingDeps = true;

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/kotlin-lsp" "$out/bin"
    cp -r ./. "$out/share/kotlin-lsp/"

    # nvim-lspconfig's kotlin_lsp runs `intellij-server --stdio`.
    makeWrapper "$out/share/kotlin-lsp/bin/intellij-server" "$out/bin/intellij-server"
    ln -s "$out/bin/intellij-server" "$out/bin/kotlin-lsp"

    runHook postInstall
  '';

  meta = {
    description = "Official Kotlin Language Server by JetBrains";
    homepage = "https://github.com/Kotlin/kotlin-lsp";
    license = pkgs.lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "intellij-server";
  };
}
