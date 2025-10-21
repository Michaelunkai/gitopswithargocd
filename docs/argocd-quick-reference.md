# ArgoCD Quick Reference

## Common Commands

### Authentication
```bash
# Login to ArgoCD server
argocd login SERVER_URL

# Change password
argocd account update-password

# List accounts
argocd account list
```

### Applications
```bash
# Create application
argocd app create APPNAME --repo REPO_URL --path PATH --dest-server SERVER --dest-namespace NAMESPACE

# Get application details
argocd app get APPNAME

# List applications
argocd app list

# Sync application
argocd app sync APPNAME

# Delete application
argocd app delete APPNAME

# Refresh application
argocd app get APPNAME --refresh

# Set sync policy to automatic
argocd app set APPNAME --sync-policy automated

# Set sync policy to manual
argocd app set APPNAME --sync-policy none
```

### Projects
```bash
# Create project
argocd proj create PROJECTNAME

# Get project details
argocd proj get PROJECTNAME

# List projects
argocd proj list

# Add destination to project
argocd proj add-destination PROJECTNAME CLUSTER URL

# Add source repo to project
argocd proj add-source PROJECTNAME REPO_URL
```

### Repositories
```bash
# Add repository
argocd repo add REPO_URL

# List repositories
argocd repo list

# Remove repository
argocd repo rm REPO_URL
```

## UI Quick Access

### Main Dashboard
- Shows all applications with their sync and health status
- Provides quick access to sync/refresh individual apps
- Shows overall system health

### Application Details Page
- **Overview**: Shows sync status, health status, and basic info
- **Tree**: Displays resource tree with live vs desired state
- **YAML**: Shows the actual Kubernetes manifests
- **History & Rollback**: Shows deployment history and allows rollbacks
- **Parameters**: Shows parameter values if using Helm/Kustomize

### Key UI Actions
- **Refresh**: Update application from Git repository
- **Sync**: Apply changes from Git to cluster
- **Hard Refresh**: Force refresh of application data
- **Rollback**: Revert to a previous deployment version

## Common Statuses

### Sync Status
- **Synced**: Live state matches desired state
- **OutOfSync**: Live state differs from desired state
- **Unknown**: Unable to determine sync status

### Health Status
- **Healthy**: All resources are healthy
- **Progressing**: Resources are progressing to a new state
- **Degraded**: At least one resource is in a failed state
- **Suspended**: Workloads are suspended (e.g., deployments with 0 replicas)
- **Unknown**: Health status could not be determined
- **Missing**: The resource does not exist in the cluster

## Troubleshooting Commands

```bash
# Check ArgoCD components status
kubectl get pods -n argocd

# Check application details with resource status
argocd app get APPNAME --show-resource-info

# View application resource tree
argocd app resources APPNAME

# Compare live vs desired manifests
argocd app diff APPNAME

# Sync with dry-run to see what would change
argocd app sync APPNAME --dry-run

# Check controller logs for issues
kubectl logs -n argocd deployment/argocd-application-controller
```

## RBAC Quick Reference

### Built-in Roles
- **role:readonly**: Read-only access to all resources
- **role:admin**: Full access to all resources
- **login**: Permission to login only

### Example policy
```
p, role:org-admin, applications, *, */*, allow
p, role:org-admin, projects, *, *, allow
g, your-github-org:your-team, role:org-admin
```

## Sync Options
```bash
# Sync with prune (delete extra resources)
argocd app sync APPNAME --prune

# Sync with force (skip resource version check)
argocd app sync APPNAME --force

# Sync only specific resource
argocd app sync APPNAME --resources GROUP/KIND:NAME

# Sync with auto-approve (for automation)
argocd app sync APPNAME --async=false
```

## Useful Shortcuts
- `argocd app list` can be shortened to `argocd app`
- `argocd proj list` can be shortened to `argocd proj`
- Use `--help` flag with any command to see available options