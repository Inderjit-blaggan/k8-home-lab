{ config, lib, pkgs, ... }:

# Shared settings for every node in the lab.
{
  system.stateVersion = "25.11";

  time.timeZone = "UTC";
  i18n.defaultLocale = "en_US.UTF-8";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "admin" ];
  };

  # Admin user. Replace the placeholder key with your real public key.
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAA_REPLACE_WITH_YOUR_PUBLIC_KEY"
    ];
  };
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    settings.PermitRootLogin = "no";
  };

  # Packages useful when debugging nodes.
  environment.systemPackages = with pkgs; [ vim git curl htop kubectl ];

  # Firewall: SSH, Kubernetes API, kubelet, Flannel VXLAN.
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 6443 10250 ];
    allowedUDPPorts = [ 8472 ];
  };
}
