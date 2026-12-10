{ pkgs, ... }:
{
  services.udev.packages = with pkgs; [
    # Scanner (also added by hardware.sane; kept to preserve rule order)
    sane-airscan

    # Microcontroller / keyboard firmware tools
    platformio-core.udev
    openocd
    qmk
    qmk-udev-rules
    qmk_hid
    via
    vial

    (pkgs.writeTextFile {
      name = "openocd-udev-rules";
      destination = "/etc/udev/rules.d/60-openocd.rules";
      text = builtins.readFile ../../../hardware/60-openocd.rules;
    })
  ];

  # Enable Removable Media
  # https://wiki.nixos.org/wiki/USB_storage_devices
  services.udisks2.enable = true;
}
