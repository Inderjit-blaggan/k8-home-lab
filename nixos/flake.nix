{
  description = "k8-home-lab: NixOS nodes running k3s";

  inputs = {
    # Pin a stable release. Bump deliberately with `nix flake update`.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs, ... }:
    let
      system = "aarch64-linux";   # Apple Silicon UTM guests
      mkNode = name: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./modules/common.nix
          ./hosts/${name}/default.nix
        ] ++ (if name == "nixos-cp1"
              then [ ./modules/k3s-server.nix ]
              else [ ./modules/k3s-agent.nix ]);
      };
    in {
      nixosConfigurations = {
        "nixos-cp1" = mkNode "nixos-cp1";
        "nixos-w1"  = mkNode "nixos-w1";
        "nixos-w2"  = mkNode "nixos-w2";
      };
    };
}
