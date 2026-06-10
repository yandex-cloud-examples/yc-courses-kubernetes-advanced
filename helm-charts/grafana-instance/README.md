# Grafana Instance Chart

Helm chart for deploying Grafana using Grafana Operator (Grafana CRD).

## Prerequisites

- Kubernetes 1.19+
- Helm 3+
- **Grafana Operator must be installed in the cluster** before deploying this chart

To install Grafana Operator:

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm install grafana-operator grafana/grafana-operator --namespace grafana-operator-system --create-namespace
```

## Installation

```bash
# Install from local chart
helm install grafana ./helm-charts/grafana-instance --namespace monitoring --create-namespace

# Or with custom values
helm install grafana ./helm-charts/grafana-instance --namespace monitoring --create-namespace -f values.yaml
```

## Configuration

The following table lists the configurable parameters and their default values:

### Grafana Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `grafana.enabled` | Enable Grafana deployment | `true` |
| `grafana.labels` | Labels for Grafana instance (used for matching GrafanaDashboard/GrafanaDataSource) | `{app: grafana}` |
| `grafana.config.security.admin_user` | Grafana admin username | `admin` |
| `grafana.config.security.admin_password` | Grafana admin password (generated if not set) | `""` |
| `grafana.deployment.replicas` | Number of Grafana replicas | `1` |
| `grafana.deployment.resources` | Resource limits and requests | See values.yaml |
| `grafana.service.type` | Service type | `ClusterIP` |
| `grafana.service.port` | Service port | `3000` |
| `grafana.ingress.enabled` | Enable Ingress | `false` |
| `grafana.httpRoute.enabled` | Enable HTTPRoute (Gateway API) | `false` |
| `grafana.httpRoute.gatewayName` | Gateway name for HTTPRoute | `gwin-gateway` |
| `grafana.httpRoute.gatewayNamespace` | Gateway namespace for HTTPRoute | `gwin-system` |
| `grafana.httpRoute.hostnames` | Hostnames for HTTPRoute | `[]` |
| `grafana.persistence.enabled` | Enable persistence | `true` |
| `grafana.persistence.size` | Persistent volume size | `10Gi` |

### Dashboard Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `dashboard.enabled` | Enable GrafanaDashboard creation | `false` |
| `dashboard.folder` | Default folder for dashboards | `General` |
| `dashboard.resyncPeriod` | Default resync period | `10m` |
| `dashboard.dashboards` | List of dashboards to create | `[]` |

### DataSource Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `datasource.enabled` | Enable GrafanaDataSource creation | `true` |
| `datasource.prometheus.enabled` | Enable Prometheus datasource | `true` |
| `datasource.prometheus.url` | Prometheus URL | `http://prometheus-operated.monitoring.svc.cluster.local:9090` |

## Usage Examples

### Basic Installation

```bash
helm install grafana ./helm-charts/grafana-instance --namespace monitoring --create-namespace
```

### With Ingress

```yaml
grafana:
  ingress:
    enabled: true
    className: nginx
    hostname: grafana.example.com
    path: /
    annotations:
      cert-manager.io/cluster-issuer: letsencrypt-prod
    tls:
      - secretName: grafana-tls
        hosts:
          - grafana.example.com
```

### With HTTPRoute (Gateway API)

```yaml
grafana:
  httpRoute:
    enabled: true
    gatewayName: gwin-gateway
    gatewayNamespace: gwin-system
    hostnames:
      - grafana.example.com
    # Advanced configuration with custom rules
    # rules:
    #   - matches:
    #       - path:
    #           type: PathPrefix
    #           value: /
    #     backendRefs:
    #       - name: grafana
    #         port: 3000
    #         kind: Service
```

### With Custom Prometheus URL

```yaml
datasource:
  prometheus:
    url: http://prometheus.monitoring.svc.cluster.local:9090
```

### With Resource Limits

```yaml
grafana:
  deployment:
    resources:
      limits:
        cpu: 1000m
        memory: 1Gi
      requests:
        cpu: 500m
        memory: 512Mi
```

## Accessing Grafana

### Port Forward

```bash
# Get Grafana service name
kubectl get svc -n monitoring

# Port forward
kubectl port-forward -n monitoring svc/grafana 3000:3000
```

Then access Grafana at `http://localhost:3000`

### Via Ingress

If Ingress is enabled, access Grafana via the configured hostname.

## Getting Admin Password

If admin password is not set in values, Grafana Operator generates it automatically. To retrieve it:

```bash
# Get Grafana admin password from secret
kubectl get secret -n monitoring grafana-admin-credentials -o jsonpath='{.data.admin-password}' | base64 -d
```

### With GrafanaDashboard from ConfigMap

```yaml
dashboard:
  enabled: true
  dashboards:
    - name: my-dashboard
      folder: "Custom"
      configMapRef:
        name: my-dashboard-configmap
        key: dashboard.json
```

### With GrafanaDashboard from URL

```yaml
dashboard:
  enabled: true
  dashboards:
    - name: example-dashboard
      url: https://raw.githubusercontent.com/grafana/grafana/main/public/dashboards/example.json
      contentCacheDuration: "1h"
```

### With GrafanaDashboard from inline JSON

```yaml
dashboard:
  enabled: true
  dashboards:
    - name: inline-dashboard
      json: |
        {
          "dashboard": {
            "title": "My Dashboard",
            "panels": []
          }
        }
```

## Integration with kube-prometheus-stack

This chart can be used with `kube-prometheus-stack` to deploy Grafana via Operator while using dashboards from kube-prometheus-stack:

1. Install `kube-prometheus-stack` with Grafana disabled:
   ```yaml
   grafana:
     enabled: false
     forceDeployDashboards: true
     operator:
       dashboardsConfigMapRefEnabled: true
       matchLabels:
         app: grafana
   ```

2. Install this chart with matching labels:
   ```yaml
   grafana:
     labels:
       app: grafana
   ```

3. Dashboards from kube-prometheus-stack will be automatically loaded into Grafana via GrafanaDashboard CRDs.

## Uninstallation

```bash
helm uninstall grafana --namespace monitoring
```

**Note:** Grafana Operator will automatically clean up the Grafana instance and related resources.

## Documentation

- [Grafana Operator Documentation](https://grafana.github.io/grafana-operator/)
- [Grafana CRD Reference](https://grafana.github.io/grafana-operator/docs/api_reference/#grafanaintegreatlyorgv1beta1)
- [GrafanaDataSource CRD Reference](https://grafana.github.io/grafana-operator/docs/api_reference/#grafanaintegreatlyorgv1beta1)

