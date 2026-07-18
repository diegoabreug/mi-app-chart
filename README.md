# Práctica: Kubernetes + Helm + Argo CD (GitOps)

## Link al repositorio
https://github.com/diegoabreug/mi-app-chart

## Explicación del flujo GitOps logrado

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

## Estructura del repositorio
```
mi-app-chart/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── _helpers.tpl
    ├── deployment.yaml
    ├── service.yaml
    └── configmap.yaml
```
