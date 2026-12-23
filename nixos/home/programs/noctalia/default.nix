{ ... }:
{
  programs.noctalia = {
    enable = true;

    # Keep Waybar / swaync / hyprpaper. Noctalia is only the control center.
    settings = {
      theme.mode = "light";

      shell.telemetry_enabled = false;

      # Waybar is the bar, so keep the panel floating under the status icons.
      shell.panel = {
        control_center_placement = "floating";
        control_center_position = "top_right";
        floating_offset = 8;
      };

      bar.default.enabled = false;
      wallpaper.enabled = false;
      notification.enable_daemon = false;
      osd.enabled = false;
      dock.enabled = false;

      control_center = {
        sidebar = "compact";
        sidebar_section = "none";
        width = 600;
        show_session_button = false;
      };
    };
  };
}
