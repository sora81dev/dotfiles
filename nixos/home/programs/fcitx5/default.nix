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

  # Old zip installs left these in the user data dir. fcitx5 loads them
  # before the Nix package, so Meltype keeps a broken @DIR@ icon path.
  home.activation.removeLegacyMeltypeFcitx5Data = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rm -f "$HOME/.local/share/fcitx5/addon/meltype.conf"
    rm -f "$HOME/.local/share/fcitx5/inputmethod/meltype.conf"
  '';

  # Ghostty reports Terminal, so Meltype defaults to code input and leaves
  # chat / Neovim insert as English. Keep config.json writable for the
  # settings app; only overlay the Ghostty General rules.
  home.activation.meltypeGhosttyGeneralProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="$HOME/.local/share/Meltype/config.json"
    mkdir -p "$(dirname "$cfg")"
    rules=${lib.escapeShellArg (builtins.readFile ./meltype-ghostty-general.json)}
    if [ ! -f "$cfg" ]; then
      printf '%s\n' "$rules" > "$cfg"
    else
      tmp="$(mktemp)"
      ${lib.getExe pkgs.jq} --argjson rules "$(printf '%s' "$rules" | ${lib.getExe pkgs.jq} '.AppRules')" '
        .AppRules = ((.AppRules // []) | map(select(.Process != "com.mitchellh.ghostty" and .Process != "ghostty"))) + $rules
      ' "$cfg" > "$tmp" && mv "$tmp" "$cfg"
    fi
  '';
}
