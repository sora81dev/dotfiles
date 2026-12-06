{ pkgs, ... }:
let
  # Unity Editor binaries installed by Unity Hub are not patched for NixOS.
  # Run ALCOM inside Unity Hub's FHS env so the editors it launches find their libraries.
  alcom = pkgs.symlinkJoin {
    name = "alcom-fhs";
    paths = [ pkgs.alcom ];
    postBuild = ''
      rm $out/bin/ALCOM
      cat > $out/bin/ALCOM <<EOF
      #!${pkgs.runtimeShell}
      exec ${pkgs.unityhub.fhsEnv}/bin/unityhub-fhs-env ${pkgs.alcom}/bin/ALCOM "\$@"
      EOF
      chmod +x $out/bin/ALCOM
    '';
  };
in
{
  home.packages = with pkgs; [
    unityhub
    # VRChat Creator Companion alternative (VCC is Windows-only)
    alcom
  ];
}
