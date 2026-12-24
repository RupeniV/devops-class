#!/bin/bash
set -euo pipefail
curl -fsSL https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-amd64 -o /tmp/kind
sudo install -m 755 /tmp/kind /usr/local/bin/kind
base="https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -fsSL "$base/bin/linux/amd64/kubectl" -o /tmp/kubectl
echo "$(curl -fsSL "$base/bin/linux/amd64/kubectl.sha256")  /tmp/kubectl" |
  sha256sum --check
sudo install -m 755 /tmp/kubectl /usr/local/bin/kubectl
kind create cluster --name shop --wait 180s
docker build -t classapp:demo .
kind load docker-image classapp:demo --name shop
kubectl --context kind-shop apply -f k8s/
for app in catalog orders; do
  kubectl --context kind-shop rollout status deployment/$app --timeout=120s
done
kubectl --context kind-shop get pods,svc
kubectl --context kind-shop port-forward svc/orders 8181:8000
