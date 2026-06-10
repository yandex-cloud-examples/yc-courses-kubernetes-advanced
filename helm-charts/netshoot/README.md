# Netshoot Helm Chart

Helm chart for deploying [netshoot](https://github.com/nicolaka/netshoot) - a network troubleshooting container.

## Description

Netshoot is a Docker + Kubernetes network trouble-shooting swiss-army container. It provides a set of networking tools for debugging network issues in Kubernetes clusters.

This chart deploys netshoot as a **Pod** (not Deployment), which is suitable for debugging and testing purposes.

## Installation

```bash
helm install netshoot ./helm-charts/netshoot -n <namespace>
```

## Usage

After installation, you can exec into the pod to use networking tools:

```bash
# Get pod name
kubectl get pods -n <namespace>

# Exec into the pod
kubectl exec -it <pod-name> -n <namespace> -- bash

# Now you can use various networking tools:
# - curl, wget
# - dig, nslookup
# - ping, traceroute
# - tcpdump, wireshark
# - netstat, ss
# - and many more...
```

## Configuration

The following table lists the configurable parameters:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `image.repository` | Image repository | `nicolaka/netshoot` |
| `image.tag` | Image tag | `latest` |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `command` | Command to run in container | `["sleep", "infinity"]` |
| `restartPolicy` | Pod restart policy | `Always` |
| `resources` | Resource limits and requests | `{}` |

## Example

```bash
# Install with custom command
helm install netshoot ./helm-charts/netshoot \
  --set command[0]=bash \
  --set command[1]=-c \
  --set command[2]="while true; do sleep 3600; done" \
  -n demo
```

