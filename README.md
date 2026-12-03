# k8-home-lab

A Kubernetes home lab for learning. NixOS runs the nodes, k3s runs the cluster,
and Argo CD and Flux manage workloads from this repo.

## Layout

```
k8-home-lab/
├── nixos/                     # Node OS, as a Nix flake
│   ├── flake.nix              # nixosConfigurations: nixos-cp1, nixos-w1, nixos-w2
│   ├── modules/               # common.nix, k3s-server.nix, k3s-agent.nix
│   └── hosts/<node>/          # per-node hostname and overrides
├── clusters/
│   └── homelab/
│       ├── flux/              # Flux bootstrap (later)
│       └── argocd/            # Argo CD root app (later)
├── infrastructure/
│   ├── base/                  # shared platform components
│   └── homelab/               # cluster-specific overlays
├── apps/
│   ├── base/                  # app manifests, e.g. web/
│   └── homelab/               # entry point kustomization for this cluster
└── docs/
    └── bootstrap.md           # step-by-step runbook
```

## Status
- Repo scaffold: done.
- NixOS nodes: written, not yet built or deployed.
- k3s: configured in the NixOS modules, not yet running.
- Flux and Argo CD: placeholders only.

## Quick start
See [docs/bootstrap.md](docs/bootstrap.md).

## Secrets
Never commit tokens, kubeconfigs or private keys. `.gitignore` covers the usual names.
