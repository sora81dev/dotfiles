{
  stdenv,
  vulkan-headers,
}:
stdenv.mkDerivation {
  pname = "vk-layer-steamvr-anv-mem";
  version = "1";
  src = ./.;

  buildInputs = [ vulkan-headers ];
  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    $CC -shared -fPIC -fvisibility=hidden -O2 -o libVkLayer_steamvr_anv_mem.so layer.c
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 libVkLayer_steamvr_anv_mem.so $out/lib/libVkLayer_steamvr_anv_mem.so
    mkdir -p $out/share/vulkan/implicit_layer.d
    substitute VkLayer_steamvr_anv_mem.json $out/share/vulkan/implicit_layer.d/VkLayer_steamvr_anv_mem.json \
      --replace-fail @lib@ $out/lib/libVkLayer_steamvr_anv_mem.so
    runHook postInstall
  '';
}
