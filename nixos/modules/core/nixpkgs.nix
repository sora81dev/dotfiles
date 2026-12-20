{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.meltype.overlays.default ];

  nixpkgs.config = {
    allowUnfree = true;
    android_sdk.accept_license = true;
  };
}
