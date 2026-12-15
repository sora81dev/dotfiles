{ config, ... }:
{
  xdg.dataFile."Steam/steam_dev.cfg".source = ../../../../Steam/steam_dev.cfg;

  # SteamVR ships this manifest with a relative library_path. OpenXR clients
  # need an absolute path outside the SteamVR directory.
  # SteamVR installs this path as a symlink. backupFileExtension only
  # moves regular files, so activation refuses to replace the link unless
  # force is set.
  xdg.configFile."openxr/1/active_runtime.json".force = true;
  xdg.configFile."openxr/1/active_runtime.json".text = ''
    {
      "file_format_version": "1.0.0",
      "runtime": {
        "VALVE_runtime_is_steamvr": true,
        "library_path": "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/SteamVR/bin/linux64/vrclient.so",
        "name": "SteamVR"
      }
    }
  '';
}
