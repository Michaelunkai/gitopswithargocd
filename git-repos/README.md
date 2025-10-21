# ArgoCD Git Repository Structures

## Directory Structure

Both staging and production repositories will follow the same directory structure:

```
repository/
├── infrastructure/           # Infrastructure as Code (IaC)
│   ├── namespaces/
│   ├── network-policies/
│   ├── ingress/
│   └── storage/
├── applications/             # Application configurations
│   ├── app1/
│   │   ├── base/
│   │   └── overlays/
│   │       ├── staging/
│   │       └── production/
│   └── app2/
├── argocd/                   # ArgoCD Application definitions
│   ├── staging/
│   └── production/
└── docs/                     # Documentation files
```

This structure allows for clear separation between infrastructure and application configurations, with environment-specific overlays for each application.