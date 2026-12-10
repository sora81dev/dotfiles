{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./programs
    ./packages

    ./packages/nixos
  ];

  _module.args = { inherit inputs; };

  # Enable Removable Media
  # https://wiki.nixos.org/wiki/USB_storage_devices
  services.udiskie = {
    enable = true;
    settings = {
      # workaround for
      # https://github.com/nix-community/home-manager/issues/632
      program_options = {
        # replace with your favorite file manager
        file_manager = "${pkgs.cosmic-files}/bin/cosmic-files";
      };
    };
  };
}
