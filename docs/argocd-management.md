# ArgoCD Management Instructions

## CLI Management

### Installing ArgoCD CLI

```bash
# Download and install argocd CLI
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd
```

### Common ArgoCD CLI Commands

```bash
# Login to ArgoCD server (replace with your server URL)
argocd login argocd-server.argocd.svc.cluster.local:443 --username admin --password $(kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d)

# List applications
argocd app list

# Get application details
argocd app get my-app-staging

# Sync an application
argocd app sync my-app-staging

# Sync with auto-pruning
argocd app sync my-app-staging --prune

# View application status
argocd app wait my-app-staging

# Rollback to previous version
argocd app rollback my-app-staging

# Create a new application
argocd app create my-new-app \
  --repo https://github.com/your-org/staging-configs.git \
  --path applications/app1/overlays/staging \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace my-app-staging \
  --sync-policy automated

# Delete an application
argocd app delete my-app-staging

# Get application history
argocd app history my-app-staging

# Set application parameter overrides
argocd app set my-app-staging -p image.tag=1.2.3

# Suspend/Resume automated sync
argocd app suspend my-app-staging
argocd app resume my-app-staging

# Patch application
argocd app patch my-app-staging -p '{"spec":{"source":{"targetRevision":"HEAD~1"}}}' --type merge
```

### Managing Multiple Environments

```bash
# Create applications for multiple environments
argocd app create my-app-staging \
  --repo https://github.com/your-org/staging-configs.git \
  --path applications/app1/overlays/staging \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace my-app-staging \
  --sync-policy automated

argocd app create my-app-production \
  --repo https://github.com/your-org/production-configs.git \
  --path applications/app1/overlays/production \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace my-app-production \
  --sync-policy automated \
  --self-heal

# Sync all applications in a project
argocd app list --project my-project --output name | xargs -I {} argocd app sync {}

# Get status of all applications in a project
argocd app list --project my-project
```

## UI Management

### Initial Setup

1. **Access ArgoCD UI**:
   - If using LoadBalancer: Get the external IP with `kubectl get svc argocd-server -n argocd`
   - If using Ingress: Access via the configured hostname
   - If using port forward: Run `kubectl port-forward svc/argocd-server -n argocd 8080:443` and access via `https://localhost:8080`

2. **Login**:
   - Username: `admin`
   - Password: Get from secret `kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d`

### Creating Applications via UI

1. Click on "Applications" in the left navigation menu
2. Click on "New App" button
3. Fill in the application details:
   - Application Name: `my-app-staging`
   - Project: `default` (or create a new project)
   - Repository URL: `https://github.com/your-org/staging-configs.git`
   - Revision: `HEAD`
   - Path: `applications/app1/overlays/staging`
   - Cluster: `https://kubernetes.default.svc`
   - Namespace: `my-app-staging`
4. Enable "Sync Policy" to automate deployments
5. Click "Create"

### Managing Applications via UI

- **Sync an application**: Click the "Sync" button on the application page
- **View sync status**: Check the sync status in the application list
- **Rollback**: Click the deployment hash in the application view and select "Rollback"
- **Edit application**: Click the pencil icon to edit application configuration
- **Delete application**: Click the trash icon to delete the application

### ArgoCD Projects Management

Projects provide a way to group applications and enforce policies:

1. **Create a project**:
   - Go to "Projects" in the UI
   - Click "New Project"
   - Fill in project details:
     - Name: `my-project`
     - Source Repositories: `*` or specific repo URL
     - Destinations: `*` or specific cluster/namespace
     - Cluster Resource Whitelist: Add allowed resource kinds

2. **Assign applications to projects**: When creating or editing applications, select the appropriate project

## ArgoCD Configuration Management

### Custom Settings

```bash
# Get current argocd-cm configmap
kubectl get configmap argocd-cm -n argocd -o yaml

# Update argocd-cm configmap to add custom settings
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  # Repository URLs that are allowed to be used
  repository.credentials: |
    - url: https://github.com/your-org/
      usernameSecret:
        name: github-creds
        key: username
      passwordSecret:
        name: github-creds
        key: password
  
  # Configure resource exclusions
  resource.exclusions: |
    - apiGroups:
      - "monitoring.coreos.com"
      kinds:
      - "PrometheusRule"
      clusters:
      - "*"
  
  # Configure resource inclusions
  resource.inclusions: |
    - apiGroups:
      - "apps"
      - "extensions"
      kinds:
      - "Deployment"
      clusters:
      - "*"
  
  # Configure kustomize build options
  kustomize.buildOptions: --enable-helm
  
  # Configure timeout settings (in seconds)
  timeout.reconciliation: 180
  timeout.hard.reconciliation: 0
```

### Managing Repository Credentials

```bash
# Create repository credentials secret
kubectl create secret -n argocd generic github-creds \
  --from-literal=username=your-username \
  --from-literal=password=your-personal-access-token

# Update argocd-cm to reference the secret
kubectl patch configmap argocd-cm -n argocd -p '{"data":{"repository.credentials":"- url: https://github.com/your-org/\n  usernameSecret:\n    name: github-creds\n    key: username\n  passwordSecret:\n    name: github-creds\n    key: password"}}'
```

## Troubleshooting Common Issues

### Application Stuck in Syncing State

1. Check the application's operation state:
   ```bash
   argocd app get my-app-staging -o yaml
   ```

2. View the operation state details:
   ```bash
   kubectl get application my-app-staging -n argocd -o yaml
   ```

3. Cancel a pending operation if needed:
   ```bash
   argocd app terminate-op my-app-staging
   ```

### Repository Connection Issues

1. Verify repository access:
   ```bash
   argocd repo list
   ```

2. Add repository if not present:
   ```bash
   argocd repo add https://github.com/your-org/staging-configs.git --username your-username --password your-token
   ```

### Health Check Problems

1. Check for resources with unknown health status:
   ```bash
   argocd app get my-app-staging --show-resources
   ```

2. Review the application manifest for correctness

3. Check cluster connectivity and permissions