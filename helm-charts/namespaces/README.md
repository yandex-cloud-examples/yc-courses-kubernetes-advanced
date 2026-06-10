# namespaces

Helm-чарт для создания Kubernetes namespace'ов с labels и annotations.

## Описание

Этот чарт позволяет создавать один или несколько Kubernetes namespace'ов с настраиваемыми labels и annotations. Это полезно для организации namespace'ов и их использования в селекторах Gateway, NetworkPolicy и других ресурсах.

## Установка

```console
$ helm install namespaces ./helm-charts/namespaces \
  --namespace default \
  --set namespaces.demo.labels.app=podinfo
```

## Удаление

```console
$ helm uninstall namespaces
```

**Внимание:** Удаление чарта не удаляет созданные namespace'ы. Это сделано намеренно, чтобы избежать случайной потери данных. Для удаления namespace'ов используйте `kubectl delete namespace <name>`.

## Конфигурация

### Параметры

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `namespaces` | Словарь namespace'ов для создания (ключ - имя namespace) | `{}` |

### Структура namespace

`namespaces` - это словарь, где ключом является имя namespace, а значением - объект с настройками:

- `labels` (опционально) - метки namespace
- `annotations` (опционально) - аннотации namespace

**Важно:** Использование словаря вместо списка позволяет безопасно удалять отдельные namespace'ы без влияния на остальные.

### Примеры

#### Базовый пример

```yaml
namespaces:
  demo:
    labels:
      app: podinfo
```

#### Несколько namespace'ов

```yaml
namespaces:
  demo:
    labels:
      app: podinfo
      environment: production
  frontend:
    labels:
      app: frontend
      environment: production
  backend:
    labels:
      app: backend
      environment: production
```

#### С annotations

```yaml
namespaces:
  demo:
    labels:
      app: podinfo
    annotations:
      description: "Namespace for podinfo application"
      managed-by: "terraform"
```

#### Namespace без labels и annotations

```yaml
namespaces:
  gwin-system: {}
  demo:
    labels:
      app: podinfo
```

#### С Terraform

```hcl
resource "helm_release" "namespaces" {
  name      = "namespaces"
  chart     = "./helm-charts/namespaces"
  namespace = "default"

  values = [
    yamlencode({
      namespaces = {
        "gwin-system" = {}
        "demo" = {
          labels = {
            app = "podinfo"
          }
        }
      }
    })
  ]
}
```

## Использование с Gateway

Этот чарт особенно полезен при использовании с Gateway API, где namespace'ы могут быть выбраны через селекторы:

```yaml
allowedRoutes:
  namespaces:
    from: Selector
    selector:
      matchLabels:
        app: podinfo
```

В этом случае namespace должен иметь соответствующий label `app: podinfo`.

## Создаваемые ресурсы

Этот чарт создает следующие ресурсы Kubernetes:

- `Namespace` (v1) - Kubernetes namespace с указанными labels и annotations

## Документация

- [Kubernetes Namespace](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Gateway API Namespace Selection](https://gateway-api.sigs.k8s.io/references/spec/#gateway.networking.k8s.io/v1.Namespace)

