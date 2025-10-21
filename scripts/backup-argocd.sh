#!/bin/bash
# backup-argocd.sh - Backup script for ArgoCD applications and configuration

set -e

NAMESPACE="argocd"
BACKUP_DIR="/root/gitops/backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="argocd-backup-$DATE"

echo "Creating backup directory: $BACKUP_DIR/$BACKUP_NAME"
mkdir -p $BACKUP_DIR/$BACKUP_NAME

echo "Backing up ArgoCD Applications..."
kubectl get applications -n $NAMESPACE -o yaml > $BACKUP_DIR/$BACKUP_NAME/applications.yaml

echo "Backing up ArgoCD AppProjects..."
kubectl get appprojects -n $NAMESPACE -o yaml > $BACKUP_DIR/$BACKUP_NAME/appprojects.yaml

echo "Backing up ArgoCD ApplicationSets..."
kubectl get applicationsets -n $NAMESPACE -o yaml > $BACKUP_DIR/$BACKUP_NAME/applicationsets.yaml

echo "Backing up ArgoCD ConfigMaps..."
kubectl get configmaps -n $NAMESPACE -l app.kubernetes.io/part-of=argocd -o yaml > $BACKUP_DIR/$BACKUP_NAME/configmaps.yaml

echo "Backing up ArgoCD Secrets..."
kubectl get secrets -n $NAMESPACE -l app.kubernetes.io/part-of=argocd -o yaml > $BACKUP_DIR/$BACKUP_NAME/secrets.yaml

echo "Backup completed: $BACKUP_DIR/$BACKUP_NAME"

# Optional: Compress the backup
cd $BACKUP_DIR
tar -czf $BACKUP_NAME.tar.gz $BACKUP_NAME
rm -rf $BACKUP_NAME
echo "Compressed backup created: $BACKUP_DIR/$BACKUP_NAME.tar.gz"