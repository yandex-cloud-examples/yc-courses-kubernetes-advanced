# k6 Helm Chart

A Helm chart for deploying k6 load testing tool in Kubernetes.

## Introduction

This chart deploys a k6 Pod for running load tests. It supports mounting ConfigMaps with k6 test scripts.

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+

## Installing the Chart

To install the chart with the release name `my-k6`:

```bash
helm install my-k6 helm-charts/k6
```

## Uninstalling the Chart

To uninstall/delete the `my-k6` deployment:

```bash
helm uninstall my-k6
```

## Configuration

The following table lists the configurable parameters and their default values:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `image.repository` | k6 image repository | `ghcr.io/grafana/k6` |
| `image.tag` | k6 image tag | `1.5.0` |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `k6.command` | Command to run k6 | `["k6", "run", "/scripts/test.js"]` |
| `k6.configMap.create` | Create a new ConfigMap | `false` |
| `k6.configMap.name` | Name of existing ConfigMap | `""` |
| `k6.configMap.content` | Content of k6 test script | See values.yaml |
| `k6.configMap.key` | Key in ConfigMap | `test.js` |
| `k6.configMap.mountPath` | Mount path for script | `/scripts` |
| `resources` | Pod resources | `{}` |
| `nodeSelector` | Node selector | `{}` |
| `tolerations` | Pod tolerations | `[]` |
| `affinity` | Pod affinity | `{}` |
| `restartPolicy` | Pod restart policy | `Always` |

## Examples

### Using a ConfigMap created by the chart

```yaml
k6:
  configMap:
    create: true
    content: |
      import http from 'k6/http';
      import { check } from 'k6';

      export const options = {
        vus: 10,
        duration: '30s',
      };

      export default function () {
        const res = http.get('http://test.k6.io');
        check(res, {
          'status is 200': (r) => r.status === 200,
        });
      }
```

### Using an existing ConfigMap

```yaml
k6:
  configMap:
    create: false
    name: my-k6-script
    key: test.js
    mountPath: /scripts
```

### Custom k6 command

```yaml
k6:
  command:
    - k6
    - run
    - --vus
    - "50"
    - --duration
    - "1m"
    - /scripts/test.js
```

## Notes

- The k6 Pod will run the test and exit. Set `restartPolicy: Never` if you don't want the Pod to restart after completion.
- When using ConfigMap, make sure the mount path matches the path in the k6 command.
