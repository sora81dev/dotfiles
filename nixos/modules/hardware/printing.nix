{ pkgs, ... }:
{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;

    drivers = with pkgs; [
      gutenprint
    ];

    browsed.enable = true;

    cups-pdf = {
      enable = true;
      instances.PDF.settings.Out = "\${HOME}/Documents/PDF";
    };
  };

  services.ipp-usb.enable = true;

  programs.system-config-printer.enable = true;

  environment.systemPackages = with pkgs; [
    papers
  ];
}
