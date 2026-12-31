{ pkgs, ... }:
{
  # OmniBook 7 14-fr0xxx emits AT scancode 0x82 for F9. atkbd does not
  # map it; hp-wmi reports KEY_MICMUTE. Mark the AT event unknown so the
  # WMI event is the one userspace sees.
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "hp-omnibook-7-14-fr0-hwdb";
      destination = "/etc/udev/hwdb.d/61-hp-omnibook-7-14-fr0.hwdb";
      text = ''
        evdev:atkbd:dmi:*:svnHP:pnHPOmniBook7Laptop14-fr0xxx:*
         KEYBOARD_KEY_82=unknown
      '';
    })
  ];

  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ];

        settings = {
          main = {
            capslock = "layer(control)";
          };
          otherlayer = { };
        };
      };
    };
  };

  # IME env vars are configured by Home Manager (i18n.inputMethod / fcitx5).
  # Do not set GTK_IM_MODULE globally on Wayland — it breaks Ghostty + fcitx5.
}
