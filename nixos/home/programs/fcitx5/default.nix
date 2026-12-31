{ pkgs, lib, ... }:
{
  # Required so fcitx5's gtk-im-module=fcitx settings apply to XWayland GTK apps.
  gtk.enable = true;

  # Japanese Inputs
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
      fcitx5-meltype
    ];
  };

  xdg.configFile."fcitx5" = {
    source = ./../../../../fcitx5;
    recursive = true;
  };

  # Meltype settings and user dictionary. Learning data in the same directory stays writable.
  xdg.dataFile."Meltype/config.json" = {
    source = ./../../../../meltype/config.json;
    force = true;
  };
  xdg.dataFile."Meltype/userdict.txt" = {
    source = ./../../../../meltype/userdict.txt;
    force = true;
  };

  # Old zip installs left these in the user data dir. fcitx5 loads them
  # before the Nix package, so Meltype keeps a broken @DIR@ icon path.
  home.activation.removeLegacyMeltypeFcitx5Data = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rm -f "$HOME/.local/share/fcitx5/addon/meltype.conf"
    rm -f "$HOME/.local/share/fcitx5/inputmethod/meltype.conf"
  '';
}
