{ config, lib, pkgs, ... }:

# k3s control plane with embedded etcd. Used by nixos-cp1 only.
{
  services.k3s = {
    enable = true;
    role = "server";
    clusterInit = true;                      # first server, embedded etcd
    # Token is created once on the node, outside git. See docs/bootstrap.md.
    tokenFile = "/var/lib/k3s-secrets/token";
    extraFlags = [
      "--write-kubeconfig-mode=0644"
      "--tls-san=nixos-cp1.lab"              # add the node IP here too
    ];
  };
}
