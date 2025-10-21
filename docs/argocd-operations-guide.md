# ArgoCD Operations Guide

## Table of Contents
1. [Accessing ArgoCD UI](#accessing-argocd-ui)
2. [Creating Applications via UI](#creating-applications-via-ui)
3. [Managing Applications](#managing-applications)
4. [Command Line Operations](#command-line-operations)
5. [Troubleshooting](#troubleshooting)

## Accessing ArgoCD UI

### Prerequisites
- ArgoCD must be installed and running
- You need kubectl access to the cluster
- ArgoCD CLI installed on your local machine

### Accessing the UI

1. Get the ArgoCD server external IP or service URL:
   ```bash
   kubectl get svc -n argocd
   ```

2. Get the initial admin password:
   ```bash
   kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
   ```

3. Access the UI by navigating to the service URL in your browser (usually `https://<service-external-ip>:443` or the LoadBalancer URL)

4. Login with username `admin` and the password from step 2

## Creating Applications via UI

### Step 1: Access the UI
1. Navigate to your ArgoCD UI in your browser
2. Login with admin credentials

### Step 2: Create New Application
1. Click the "New App" button
2. Fill in the application details:
   - **Application Name**: Unique name for your application
   - **Project**: Select default if creating a simple app
   - **Repository URL**: Git repository containing your Kubernetes manifests
   - **Revision**: Usually HEAD or a specific branch/tag
   - **Path**: Path to the manifests within the repository
   - **Destination Cluster**: Choose your cluster (usually in-cluster)
   - **Destination Namespace**: Namespace to deploy to

### Step 3: Set Sync Policy
- Choose between manual or automatic sync
- For automatic sync, you can set prune and self-heal options

### Step 4: Create
Click "Create" to create the application.

## Managing Applications

### Syncing Applications
1. Navigate to the application
2. Click "Sync" to manually sync the application
3. Review the changes and click "Sync" again to confirm

### Rolling Back Changes
1. Go to the application details
2. Click on "History & Rollback" tab
3. Select a previous version from the history
4. Click "Rollback" to revert to that version

### Viewing Application Status
- **Sync Status**: Shows if the live state matches the desired state
- **Health Status**: Shows if the deployed resources are healthy
- **Resource Tree**: Shows all the resources belonging to the application

## Command Line Operations

### Install ArgoCD CLI
```bash
# On macOS:
brew install argocd

# On Linux:
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd
```

### Login to ArgoCD Server
```bash
# Get the URL of your ArgoCD server
export ARGOCD_SERVER=$(kubectl get svc argocd-server -n argocd -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

# Or if using ClusterIP service:
kubectl port-forward svc/argocd-server -n argocd 8080:443
export ARGOCD_SERVER=localhost:8080

# Login with admin password
argocd login $ARGOCD_SERVER
```

### Create Applications
```bash
# Create an application from command line
argocd app create guestbook \
    --repo https://github.com/argoproj/argocd-example-apps.git \
    --path guestbook \
    --dest-server https://kubernetes.default.svc \
    --dest-namespace default
```

### List Applications
```bash
# List all applications
argocd app list

# List applications in a specific project
argocd app list --project my-project
```

### Get Application Details
```bash
# Get detailed information about an application
argocd app get guestbook

# Get application manifest
argocd app get guestbook --show-managed-fields
```

### Sync Applications
```bash
# Sync an application
argocd app sync guestbook

# Sync only specific resources
argocd app sync guestbook --resources Deployment:guestbook-ui

# Sync with prune (delete resources that are not in the Git repository)
argocd app sync guestbook --prune

# Sync with force (useful when there are resource field conflicts)
argocd app sync guestbook --force
```

### Rollback Applications
```bash
# Rollback to the previous version
argocd app rollback guestbook

# Rollback to a specific revision
argocd app rollback guestbook --revision 123abc
```

### Delete Applications
```bash
# Delete an application and all its resources
argocd app delete guestbook

# Delete an application but keep the live resources
argocd app delete guestbook --cascade=false
```

### Manage App Projects
```bash
# Create a new project
argocd proj create my-project

# Add destination to project
argocd proj add-destination my-project https://kubernetes.default.svc prod

# Add source repository to project
argocd proj add-source my-project https://github.com/my-org/my-repo
```

### Bulk Operations
```bash
# Sync multiple applications
argocd app list --project my-project | xargs -I {} argocd app sync {}

# Refresh multiple applications
argocd app list --selector app.kubernetes.io/instance=guestbook | xargs -I {} argocd app get {} --refresh
```

## Troubleshooting

### Application Stuck in OutOfSync
1. Check if your Git repository is accessible
2. Ensure the correct path is specified in the repository
3. Verify that the manifests in Git are valid
4. Check the ArgoCD logs: `kubectl logs -n argocd deployment/argocd-application-controller`

### Application Stuck in Progressing
1. Check the application resources for errors
2. Verify that the Kubernetes cluster is accessible
3. Review the controller logs for any issues

### Sync Fails
1. Check the sync logs in the UI
2. Try manual sync from CLI with verbose output: `argocd app sync --verbose`
3. Verify RBAC permissions for the ArgoCD service accounts

### Health Checks Stuck in Unknown
1. Verify that the resources are properly configured
2. Check if the health assessment is correctly configured for the resource types
3. Ensure the resource definitions are correct and without errors

### Common Commands for Troubleshooting
```bash
# Check ArgoCD service status
kubectl get pods -n argocd

# View ArgoCD application controller logs
kubectl logs -n argocd deployment/argocd-application-controller

# View ArgoCD server logs
kubectl logs -n argocd deployment/argocd-server

# View ArgoCD repo server logs
kubectl logs -n argocd deployment/argocd-repo-server

# Get detailed application information
argocd app get my-app --show-resource-info

# Refresh application
argocd app get my-app --refresh

# Synchronize with dry-run to see what would change
argocd app sync my-app --dry-run
```

## Best Practices

1. **Use Automatic Sync with Prune Cautiously**: Automatic sync helps maintain desired state, but enabling prune can be dangerous. Ensure your Git repository is the source of truth before enabling prune.

2. **Review Changes Before Syncing**: Always review changes before manually syncing applications, especially in production environments.

3. **Use Projects for Organization**: Organize applications by function or team using ArgoCD projects for better access control and organization.

4. **Implement Proper RBAC**: Configure Role-Based Access Control to limit what users can do with different applications.

5. **Monitor ArgoCD Itself**: Set up monitoring and alerting for ArgoCD components to ensure they are functioning properly.

6. **Backup ArgoCD Configuration**: Regularly backup your ArgoCD configuration and application definitions to ensure recoverability.

## Security

### Changing Admin Password
```bash
# Change the admin password
argocd account update-password
```

### Using Different Authentication Methods
```bash
# Configure RBAC for specific users
kubectl create -n argocd secret generic my-user-password \
    --from-literal='password=$2a$10$w8ER9yZQg3LKYgOz4.tr7uI6hKQbTx7d9h4D1qL165KZ9qKp8024G' \
    --from-literal='accounts'='my-user:login' \
    --output json --dry-run=client | kubectl apply -f -
```

This guide should help you effectively manage your ArgoCD applications through both the UI and CLI!