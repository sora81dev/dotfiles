{ options, ... }:
{
  time.timeZone = "Asia/Tokyo";
  networking.timeServers = options.networking.timeServers.default ++ [ "ntp.nict.jp" ];
}
