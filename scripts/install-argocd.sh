#!/bin/bash
# Install ArgoCD script

set -e

echo "Installing ArgoCD..."

# Create namespace
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
kubectl apply -n argocd -f /root/gitops/argocd/install.yaml

# Apply RBAC configuration
kubectl apply -n argocd -f /root/gitops/argocd/rbac.yaml

# Apply ingress configuration (if using ingress)
kubectl apply -n argocd -f /root/gitops/argocd/ingress.yaml

# Wait for pods to be ready
echo "Waiting for ArgoCD pods to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=120s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-application-controller -n argocd --timeout=120s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-repo-server -n argocd --timeout=120s

echo "ArgoCD installation completed!"
echo "Initial password for 'admin' user is 'argocd' (change this immediately in production)"