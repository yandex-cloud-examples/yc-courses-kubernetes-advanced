# ServiceMonitor Helm Chart

Универсальный Helm чарт для создания ресурсов Prometheus ServiceMonitor.

## Описание

Этот чарт позволяет создавать один или несколько ServiceMonitor ресурсов для автоматического обнаружения сервисов Prometheus Operator'ом.

## Установка

```bash
helm install my-servicemonitor ./helm-charts/servicemonitor \
  --namespace monitoring \
  --values my-values.yaml
```

## Конфигурация

### Базовый пример

```yaml
serviceMonitors:
  - enabled: true
    name: my-app-monitor
    namespace: monitoring
    selector:
      matchLabels:
        app.kubernetes.io/name: my-app
    endpoints:
      - port: metrics
        path: /metrics
        interval: 30s
```

### Пример с несколькими ServiceMonitor

```yaml
serviceMonitors:
  - enabled: true
    name: frontend-monitor
    namespace: monitoring
    selector:
      matchLabels:
        app: frontend
    endpoints:
      - port: http
        path: /metrics
        interval: 15s
  
  - enabled: true
    name: backend-monitor
    namespace: monitoring
    selector:
      matchLabels:
        app: backend
    endpoints:
      - port: metrics
        path: /metrics
        interval: 30s
```

### Пример с namespaceSelector

```yaml
serviceMonitors:
  - enabled: true
    name: multi-namespace-monitor
    namespace: monitoring
    namespaceSelector:
      matchNames:
        - production
        - staging
    selector:
      matchLabels:
        monitoring: enabled
    endpoints:
      - port: metrics
        path: /metrics
```

### Пример с TLS и аутентификацией

```yaml
serviceMonitors:
  - enabled: true
    name: secure-monitor
    namespace: monitoring
    selector:
      matchLabels:
        app: secure-app
    endpoints:
      - port: https
        path: /metrics
        scheme: https
        tlsConfig:
          insecureSkipVerify: false
          caFile: /etc/prometheus/secrets/ca/ca.crt
        basicAuth:
          username:
            name: prometheus-auth
            key: username
          password:
            name: prometheus-auth
            key: password
```

### Пример с relabeling

```yaml
serviceMonitors:
  - enabled: true
    name: relabel-monitor
    namespace: monitoring
    selector:
      matchLabels:
        app: my-app
    endpoints:
      - port: metrics
        path: /metrics
        relabelings:
          - sourceLabels: [__meta_kubernetes_pod_name]
            targetLabel: pod_name
          - sourceLabels: [__meta_kubernetes_namespace]
            targetLabel: namespace
        metricRelabelings:
          - sourceLabels: [__name__]
            regex: 'my_metric_.*'
            action: keep
```

## Параметры

### Глобальные параметры

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `nameOverride` | Переопределение имени чарта | `""` |
| `fullnameOverride` | Переопределение полного имени чарта | `""` |

### Параметры ServiceMonitor

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `serviceMonitors[].enabled` | Включить создание ServiceMonitor | `false` |
| `serviceMonitors[].name` | Имя ServiceMonitor | Имя чарта |
| `serviceMonitors[].namespace` | Namespace для ServiceMonitor | Namespace релиза |
| `serviceMonitors[].labels` | Дополнительные метки | `{}` |
| `serviceMonitors[].annotations` | Дополнительные аннотации | `{}` |
| `serviceMonitors[].jobLabel` | Метка для job name | `""` |
| `serviceMonitors[].targetLabels` | Метки для переноса с сервиса | `[]` |
| `serviceMonitors[].podTargetLabels` | Метки для переноса с подов | `[]` |
| `serviceMonitors[].selector` | Селектор для выбора сервисов | `{}` |
| `serviceMonitors[].namespaceSelector` | Селектор для выбора namespace | Namespace ServiceMonitor |
| `serviceMonitors[].endpoints` | Список endpoints для скрейпинга | `[]` |
| `serviceMonitors[].sampleLimit` | Лимит образцов на скрейп | `0` (без лимита) |
| `serviceMonitors[].targetLimit` | Лимит целей на скрейп | `0` (без лимита) |

### Параметры Endpoint

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `endpoints[].port` | Имя или номер порта сервиса | Обязательно |
| `endpoints[].targetPort` | Порт для прямого скрейпинга подов | `""` |
| `endpoints[].path` | Путь к метрикам | `/metrics` |
| `endpoints[].scheme` | Схема (http/https) | `http` |
| `endpoints[].interval` | Интервал скрейпинга | `30s` |
| `endpoints[].scrapeTimeout` | Таймаут скрейпинга | `10s` |
| `endpoints[].honorLabels` | Учитывать метки цели | `false` |
| `endpoints[].honorTimestamps` | Учитывать временные метки цели | `true` |
| `endpoints[].tlsConfig` | Конфигурация TLS | `{}` |
| `endpoints[].bearerTokenFile` | Файл с bearer токеном | `""` |
| `endpoints[].bearerTokenSecret` | Secret с bearer токеном | `{}` |
| `endpoints[].basicAuth` | Базовая аутентификация | `{}` |
| `endpoints[].oauth2` | OAuth2 аутентификация | `{}` |
| `endpoints[].authorization` | Авторизация | `{}` |
| `endpoints[].relabelings` | Конфигурация relabeling | `[]` |
| `endpoints[].metricRelabelings` | Конфигурация metric relabeling | `[]` |

## Примеры использования

### Мониторинг одного сервиса

```yaml
serviceMonitors:
  - enabled: true
    name: podinfo-monitor
    selector:
      matchLabels:
        app.kubernetes.io/name: podinfo
    endpoints:
      - port: http
        path: /metrics
        interval: 15s
```

### Мониторинг всех сервисов в namespace

```yaml
serviceMonitors:
  - enabled: true
    name: all-services-monitor
    namespaceSelector:
      matchNames:
        - production
    selector:
      matchLabels: {}
    endpoints:
      - port: metrics
        path: /metrics
```

### Мониторинг с фильтрацией по меткам namespace

```yaml
serviceMonitors:
  - enabled: true
    name: labeled-namespaces-monitor
    namespaceSelector:
      matchLabels:
        monitoring: enabled
    selector:
      matchLabels:
        app.kubernetes.io/name: my-app
    endpoints:
      - port: metrics
        path: /metrics
```

## Требования

- Kubernetes 1.19+
- Prometheus Operator установлен в кластере
- CRD `ServiceMonitor` должен быть установлен

## Лицензия

MIT
