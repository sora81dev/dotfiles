{ ... }: {
  systemd.network = {
    enable = true;
    wait-online.enable = false;

    networks."25-can" = {
      matchConfig.Type = "can";
      linkConfig.RequiredForOnline = "no";
      canConfig.BitRate = "1000K";
    };
  };

  services.resolved.enable = false;

  # Pin home Wi-Fi to 5GHz (a 2.4GHz AP broadcasts the same SSID and caps at ~60Mbps).
  # SSID/PSK live outside the repo: /etc/NetworkManager/wifi.env (HOME_5G_SSID=..., HOME_5G_PSK=...)
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;

    ensureProfiles = {
      environmentFiles = [ "/etc/NetworkManager/wifi.env" ];
      profiles."home-5g" = {
        connection = {
          id = "home-5g";
          type = "wifi";
          autoconnect-priority = 10;
        };
        wifi = {
          ssid = "$HOME_5G_SSID";
          mode = "infrastructure";
          band = "a";
        };
        wifi-security = {
          key-mgmt = "wpa-psk";
          psk = "$HOME_5G_PSK";
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
    };
  };
}
