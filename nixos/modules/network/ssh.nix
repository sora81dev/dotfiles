{ ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = false;

    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Allow SSH only over Tailscale
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];
}
