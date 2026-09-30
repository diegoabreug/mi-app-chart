# GitOps Deployment with Kubernetes, Helm and Argo CD

A Helm chart deployed to Kubernetes through **Argo CD**, so a `git push` is the only step needed to change what runs in the cluster.

**How it works:** Git push → Argo CD detects the new commit → syncs → Kubernetes updates itself. No manual `kubectl apply` or `helm upgrade`.

- **Helm chart** (`mi-app-chart/`): Deployment, Service and ConfigMap, parameterized in `values.yaml` (replicas, image, resources)
- **Argo CD Application** (`argocd/application.yaml`): watches `main`, with automated sync, `selfHeal` and `prune`
- **Verified:** changing `replicaCount` from 2 to 4 and pushing scaled the Deployment automatically

### Tech stack
Kubernetes · Helm 3 · Argo CD · GitOps · Nginx

### Try it
```bash
# Install Argo CD, then register the app
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -n argocd -f argocd/application.yaml

# Render the chart locally
helm template mi-app ./mi-app-chart
```

---

## Práctica: Kubernetes + Helm + Argo CD (GitOps)

### Link al repositorio
https://github.com/diegoabreug/mi-app-chart

### Explicación del flujo GitOps logrado

El repositorio Git es la única fuente de verdad del estado deseado del
clúster. El Helm Chart (`mi-app-chart/`) define cómo debe verse la
aplicación (Deployment, Service, ConfigMap) y sus parámetros configurables
viven en `values.yaml` (número de réplicas, versión de imagen, etc).

Argo CD corre dentro del clúster de Kubernetes (namespace `argocd`) y
vigila continuamente ese repositorio a través de una Application
(`mi-app-gitops`) que apunta al repo, la rama `main` y la carpeta del
chart. Cuando detecta una diferencia entre lo que está declarado en Git y
lo que realmente existe en el clúster, la corrige automáticamente
(`selfHeal: true`) y aplica los cambios sin intervención manual
(`automated`), es decir: **Git push → Argo CD detecta el cambio →
sincroniza → Kubernetes se actualiza solo**, sin ejecutar `kubectl apply`
ni `helm upgrade` manualmente.

Esto se validó modificando `values.yaml` (cambiando `replicaCount` de 2 a
4), haciendo commit y push al repositorio, y observando cómo Argo CD
detectó el nuevo commit (visible en el campo `REVISION` de la Application,
que pasó a coincidir con el hash del commit) y escaló automáticamente el
Deployment de 2 a 4 réplicas en el namespace `mi-app`, sin ninguna acción
manual sobre el clúster.

### Estructura del repositorio
```
mi-app-chart/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── _helpers.tpl
    ├── deployment.yaml
    ├── service.yaml
    └── configmap.yaml
argocd/
└── application.yaml
```
