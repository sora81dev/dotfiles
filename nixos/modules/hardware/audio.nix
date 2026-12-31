{ pkgs, ... }:
let
  # PipeWire mutes the default source in software, so the kernel
  # audio-micmute trigger never sees F9 / wpctl mic mute.
  micmuteLedSync = pkgs.writeShellApplication {
    name = "micmute-led-sync";
    runtimeInputs = with pkgs; [
      brightnessctl
      gnugrep
      wireplumber
    ];
    text = ''
      led=/sys/class/leds/hda::micmute
      if [ ! -e "$led/brightness" ]; then
        exit 0
      fi

      last=""
      while true; do
        muted=0
        if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q '\[MUTED\]'; then
          muted=1
        fi

        if [ "$muted" != "$last" ]; then
          brightnessctl -q -d 'hda::micmute' set "$muted" >/dev/null
          last="$muted"
        fi

        sleep 0.3
      done
    '';
  };
in
{
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;

    alsa.enable = true;
    alsa.support32Bit = true;

    pulse.enable = true;
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
    pamixer
  ];

  # Kernel audio-mute follows PipeWire speaker mute. Writing brightness
  # (for example with brightnessctl) switches the trigger to none.
  systemd.services.hp-mute-led-trigger = {
    description = "Bind the HP speaker mute LED to the audio-mute trigger";
    after = [ "sound.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      if [ -e /sys/class/leds/hda::mute/trigger ]; then
        echo audio-mute > /sys/class/leds/hda::mute/trigger
      fi
    '';
  };

  powerManagement.resumeCommands = ''
    if [ -e /sys/class/leds/hda::mute/trigger ]; then
      echo audio-mute > /sys/class/leds/hda::mute/trigger
    fi
  '';

  systemd.user.services.micmute-led-sync = {
    description = "Sync the HP mic-mute LED with the default PipeWire source";
    after = [
      "pipewire.service"
      "wireplumber.service"
    ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${micmuteLedSync}/bin/micmute-led-sync";
      Restart = "always";
      RestartSec = 2;
    };
  };
}
