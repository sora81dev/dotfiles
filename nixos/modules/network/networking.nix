{ pkgs, ... }:
let
  # Keep the home SSID on 5GHz even if NetworkManager recreates an unlocked profile.
  # SSID/PSK live outside the repo: /etc/NetworkManager/wifi.env
  pinHomeWifi5GHz = pkgs.writeShellApplication {
    name = "pin-home-wifi-5ghz";
    runtimeInputs = [
      pkgs.networkmanager
      pkgs.iw
      pkgs.gawk
    ];
    text = ''
      wifi_env=/etc/NetworkManager/wifi.env
      if [[ ! -r $wifi_env ]]; then
        exit 0
      fi

      set -a
      # shellcheck disable=SC1090
      source "$wifi_env"
      set +a

      if [[ -z ''${HOME_5G_SSID:-} ]]; then
        exit 0
      fi

      home_2g_ssid=''${HOME_5G_SSID%-5G}

      while IFS=: read -r name type; do
        [[ $type == "802-11-wireless" || $type == "wifi" ]] || continue
        ssid=$(nmcli -g 802-11-wireless.ssid connection show "$name" 2>/dev/null || true)

        if [[ $ssid == "$HOME_5G_SSID" ]]; then
          band=$(nmcli -g 802-11-wireless.band connection show "$name" 2>/dev/null || true)
          if [[ $band != "a" ]]; then
            nmcli connection modify "$name" 802-11-wireless.band a
          fi
          if [[ $name != "home-5g" ]]; then
            nmcli connection modify "$name" connection.autoconnect no
          fi
        elif [[ $home_2g_ssid != "$HOME_5G_SSID" && $ssid == "$home_2g_ssid" ]]; then
          nmcli connection modify "$name" connection.autoconnect no
        fi
      done < <(nmcli -t -f NAME,TYPE connection show)

      iface=$(nmcli -t -f DEVICE,TYPE,STATE device status | awk -F: '$2 == "wifi" && $3 == "connected" { print $1; exit }')
      [[ -n ''${iface:-} ]] || exit 0

      current_ssid=$(iw dev "$iface" link | awk -F': ' '/SSID:/ { print $2; exit }')
      freq=$(iw dev "$iface" link | awk '/freq:/ { print int($2); exit }')
      five_ghz_visible=$(nmcli -t -f SSID,FREQ device wifi list --rescan no | awk -F: -v ssid="$HOME_5G_SSID" '$1 == ssid && $2 + 0 >= 5000 { found = 1 } END { print found + 0 }')

      if [[ $five_ghz_visible == 1 ]]; then
        if [[ $current_ssid == "$HOME_5G_SSID" && ''${freq:-0} -lt 5000 ]]; then
          nmcli connection up home-5g ifname "$iface"
        elif [[ $home_2g_ssid != "$HOME_5G_SSID" && $current_ssid == "$home_2g_ssid" ]]; then
          nmcli connection up home-5g ifname "$iface"
        fi
      fi
    '';
  };
in
{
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

    dispatcherScripts = [
      {
        type = "basic";
        source = pkgs.writeShellScript "pin-home-wifi-5ghz-dispatcher" ''
          case "''${2-}" in
            up|dhcp4-change|connectivity-change) ;;
            *) exit 0 ;;
          esac
          ${pinHomeWifi5GHz}/bin/pin-home-wifi-5ghz
        '';
      }
    ];
  };

  systemd.services.pin-home-wifi-5ghz = {
    description = "Pin home Wi-Fi to 5GHz";
    after = [ "NetworkManager.service" ];
    wants = [ "NetworkManager.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pinHomeWifi5GHz}/bin/pin-home-wifi-5ghz";
    };
  };
}
