# Bootstrap runbook

Order of work. Each phase has a check. Do not skip a check.

## 0. Prerequisites on the Mac
- UTM installed (`brew install --cask utm`).
- `kubectl` at `/opt/homebrew/bin/kubectl`.
- Optional: Nix on the Mac, for `nix flake check`. Otherwise run it on a VM.

## 1. Create the three VMs (manual, in UTM)
Virtualize, Linux, aarch64, Shared Network, NixOS minimal installer ISO.

| VM | vCPU | RAM | Disk |
| :--- | :--- | :--- | :--- |
| nixos-cp1 | 4 | 6 GiB | 40 GiB |
| nixos-w1 | 2 | 4 GiB | 30 GiB |
| nixos-w2 | 2 | 4 GiB | 30 GiB |

Install a minimal NixOS by hand, create user `admin`, and enable SSH. Then duplicate
each VM in UTM as a clean baseline. Check: `ssh admin@<ip> uname -m` prints `aarch64`.

## 2. Put your SSH key in the flake
Replace `AAAA_REPLACE_WITH_YOUR_PUBLIC_KEY` in `nixos/modules/common.nix`.

## 3. Create the k3s token (once, outside git)
```bash
# on the Mac
openssl rand -hex 32 > ~/.config/homelab/k3s-token && chmod 600 ~/.config/homelab/k3s-token
# copy to each node, then restrict it
scp ~/.config/homelab/k3s-token admin@<cp1-ip>:/tmp/token
ssh admin@<cp1-ip> 'sudo install -d -m 700 /var/lib/k3s-secrets && sudo install -m 600 /tmp/token /var/lib/k3s-secrets/token && rm /tmp/token'
```
Repeat for `nixos-w1` and `nixos-w2`. `/var/lib` survives reboots, unlike `/run`.

## 4. Build and apply
Check the flake, then build on the node. Nothing changes until `switch`.
```bash
cd nixos
nix flake check                                   # on a Mac with Nix, or on a VM
nixos-rebuild build --flake .#nixos-cp1 --build-host admin@<cp1-ip>
nixos-rebuild switch --flake .#nixos-cp1 --target-host admin@<cp1-ip> --use-remote-sudo
```
Then the workers, with `.#nixos-w1` and `.#nixos-w2`.

## 5. Kubeconfig on the Mac
```bash
scp admin@<cp1-ip>:/etc/rancher/k3s/k3s.yaml ~/.kube/homelab.yaml
sed -i '' 's/127.0.0.1/<cp1-ip>/' ~/.kube/homelab.yaml
export KUBECONFIG=~/.kube/homelab.yaml
kubectl get nodes -o wide          # expect 3 Ready nodes
```

## 6. Workloads (manual apply, before GitOps)
```bash
kubectl create namespace lab
kubectl apply -k apps/homelab
kubectl -n lab get pods -o wide    # expect replicas spread across nodes
```
Check with a port-forward: `kubectl -n lab port-forward svc/web 8080:80`, then `curl localhost:8080`.

## 7. Roadmap (not yet done)
- Flux: `flux bootstrap github` into `clusters/homelab/flux`.
- Argo CD: install, then a root Application in `clusters/homelab/argocd` pointing at `apps/homelab`.
- Pick one GitOps tool to own `apps/homelab`, or split ownership. Running both on the same resources causes drift fights.
