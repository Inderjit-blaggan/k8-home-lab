{ config, lib, pkgs, ... }:

# k3s worker. Used by nixos-w1 and nixos-w2.
{
  services.k3s = {
    enable = true;
    role = "agent";
    serverAddr = "https://nixos-cp1.lab:6443";   # or the cp1 IP
    tokenFile = "/var/lib/k3s-secrets/token";
  };
}
