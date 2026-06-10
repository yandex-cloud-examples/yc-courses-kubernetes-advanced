# CiliumNetworkPolicy Helm Chart

A universal Helm chart for creating CiliumNetworkPolicy resources.

## Prerequisites

- Kubernetes 1.16+
- Helm 3+
- Cilium CNI installed in the cluster

## Installation

```bash
# Install from local chart
helm install my-policy ./helm-charts/ciliumnetworkpolicy \
  --namespace default \
  --values my-values.yaml
```

## Configuration

The chart is designed to be flexible, allowing you to define multiple `CiliumNetworkPolicy` resources within a single Helm release.
You configure policies by providing a list under the `policies` key in your `values.yaml`.

### `policies` List

Each item in the `policies` list represents a single `CiliumNetworkPolicy` resource.

| Parameter | Description | Required | Default |
|-----------|-------------|----------|---------|
| `enabled` | Enable/disable this policy | Yes | `false` |
| `name` | Name of the CiliumNetworkPolicy | Yes | - |
| `namespace` | Namespace where the policy will be created | No | Release namespace |
| `description` | Optional description comment in the policy | No | - |
| `additionalLabels` | Additional labels to add to the policy metadata | No | `{}` |
| `annotations` | Annotations to add to the policy metadata | No | `{}` |
| `endpointSelector` | Selector for pods to which this policy applies | Yes | `{}` |
| `ingress` | List of ingress rules | No | - |
| `egress` | List of egress rules | No | - |

### `endpointSelector`

The `endpointSelector` field is required and selects which pods the policy applies to.

```yaml
endpointSelector:
  matchLabels:
    app.kubernetes.io/name: podinfo
```

You can also use `matchExpressions`:

```yaml
endpointSelector:
  matchExpressions:
    - key: app.kubernetes.io/name
      operator: In
      values:
        - podinfo
        - backend
```

### Ingress Rules

Ingress rules define what traffic is allowed to reach the selected pods.

#### Allow from specific endpoints (pods)

```yaml
ingress:
  - fromEndpoints:
      - matchLabels:
          k8s:io.kubernetes.pod.namespace: frontend
    toPorts:
      - ports:
          - port: "8080"
            protocol: TCP
```

#### Allow from CIDR

```yaml
ingress:
  - fromCIDR:
      - "10.0.0.0/8"
      - "192.168.1.0/24"
    toPorts:
      - ports:
          - port: "443"
            protocol: TCP
```

#### Deny all ingress

```yaml
ingress:
  - {}
```

### Egress Rules

Egress rules define what traffic is allowed from the selected pods.

#### Allow to specific endpoints

```yaml
egress:
  - toEndpoints:
      - matchLabels:
          k8s-app: kube-dns
          k8s:io.kubernetes.pod.namespace: kube-system
    toPorts:
      - ports:
          - port: "53"
            protocol: UDP
```

#### Allow DNS with DNS rules

```yaml
egress:
  - toEndpoints:
      - matchLabels:
          k8s-app: kube-dns
          k8s:io.kubernetes.pod.namespace: kube-system
    toPorts:
      - ports:
          - port: "53"
            protocol: UDP
      rules:
        dns:
          - matchPattern: "*"
          - matchName: "api.example.com"
```

#### Allow to FQDNs

```yaml
egress:
  - toFQDNs:
      - matchPattern: "*.example.com"
      - matchName: "api.example.com"
```

#### Allow to CIDR

```yaml
egress:
  - toCIDR:
      - "10.0.0.0/8"
    toPorts:
      - ports:
          - port: "443"
            protocol: TCP
```

#### Allow to entities

```yaml
egress:
  - toEntities:
      - kube-apiserver
      - host
      - cluster
    toPorts:
      - ports:
          - port: "443"
            protocol: TCP
```

#### Deny all egress

```yaml
egress:
  - {}
```

## Examples

### Example 1: Allow frontend to access backend

```yaml
policies:
  - enabled: true
    name: allow-frontend-backend
    namespace: production
    endpointSelector:
      matchLabels:
        app: backend
    ingress:
      - fromEndpoints:
          - matchLabels:
              k8s:io.kubernetes.pod.namespace: frontend
        toPorts:
          - ports:
              - port: "8080"
                protocol: TCP
```

### Example 2: Deny all traffic

```yaml
policies:
  - enabled: true
    name: deny-all
    namespace: production
    endpointSelector:
      matchLabels:
        app: sensitive-app
    ingress:
      - {}
    egress:
      - {}
```

### Example 3: Allow DNS and external API access

```yaml
policies:
  - enabled: true
    name: allow-dns-and-api
    namespace: production
    endpointSelector:
      matchLabels:
        app: myapp
    egress:
      # Allow DNS
      - toEndpoints:
          - matchLabels:
              k8s-app: kube-dns
              k8s:io.kubernetes.pod.namespace: kube-system
        toPorts:
          - ports:
              - port: "53"
                protocol: UDP
            rules:
              dns:
                - matchPattern: "*"
      # Allow external API
      - toFQDNs:
          - matchName: "api.example.com"
        toPorts:
          - ports:
              - port: "443"
                protocol: TCP
```

## Advanced Features

### Using matchExpressions

```yaml
endpointSelector:
  matchExpressions:
    - key: app.kubernetes.io/name
      operator: In
      values:
        - podinfo
        - backend
    - key: environment
      operator: NotIn
      values:
        - test
```

### Combining multiple selectors

```yaml
endpointSelector:
  matchLabels:
    app: backend
  matchExpressions:
    - key: tier
      operator: In
      values:
        - api
```

### Complex port rules with HTTP rules

```yaml
toPorts:
  - ports:
      - port: "80"
        protocol: TCP
    rules:
      http:
        - method: "GET"
          path: "/api/v1/*"
```

## Notes

- If `ingress` is not specified, all ingress traffic is allowed by default (unless there's another policy that denies it).
- If `egress` is not specified, all egress traffic is allowed by default (unless there's another policy that denies it).
- Empty ingress/egress rules (`- {}`) explicitly deny all traffic in that direction.
- Multiple policies can apply to the same pod - they are evaluated together.
- Policies are namespace-scoped, but can reference pods in other namespaces using namespace labels.

## References

- [Cilium Network Policy Documentation](https://docs.cilium.io/en/stable/policy/language/)
- [CiliumNetworkPolicy API Reference](https://docs.cilium.io/en/stable/policy/language/#ciliumnetworkpolicy)
