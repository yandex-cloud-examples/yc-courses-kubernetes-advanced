# gwin-resources

Helm-чарт для развертывания ресурсов gwin (YCCertificate, Gateway и GatewayPolicy) в кластерах Kubernetes Yandex Cloud.

Этот чарт создает:
- `YCCertificate` - Custom resource для ссылки на сертификаты из Yandex Cloud Certificate Manager
- `Gateway` - ресурс Kubernetes Gateway API для настройки Application Load Balancer
- `GatewayPolicy` - политика для настройки параметров Gateway (вместо аннотаций, где это возможно)

## Требования

- Кластер Kubernetes с установленным контроллером gwin
- Контроллер gwin должен быть развернут и работать в кластере
- Сертификат из Yandex Cloud Certificate Manager (для YCCertificate)

## Установка чарта

Для установки чарта с именем релиза `gwin-resources`:

```console
$ helm install gwin-resources ./helm-charts/gwin-resources \
  --namespace gwin-system \
  --create-namespace
```

## Удаление чарта

Для удаления релиза `gwin-resources`:

```console
$ helm uninstall gwin-resources --namespace gwin-system
```

## Конфигурация

В следующей таблице перечислены настраиваемые параметры и их значения по умолчанию:

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `namespace` | Namespace, в котором будут созданы ресурсы | `gwin-system` |
| `ycCertificate.enabled` | Включить создание ресурса YCCertificate | `true` |
| `ycCertificate.name` | Имя ресурса YCCertificate | `""` |
| `ycCertificate.certificateID` | ID сертификата из Yandex Cloud Certificate Manager | `""` |
| `gateway.enabled` | Включить создание ресурса Gateway | `true` |
| `gateway.name` | Имя ресурса Gateway | `gwin-gateway` |
| `gateway.annotations` | Аннотации Gateway (только для настроек, которые нельзя перенести в GatewayPolicy) | `{}` |
| `gateway.gatewayClassName` | Имя класса Gateway | `gwin-default` |
| `gateway.listeners` | Список слушателей Gateway | См. values.yaml |
| `gateway.addresses` | Список адресов Gateway | См. values.yaml |
| `gatewayPolicy.enabled` | Включить создание ресурса GatewayPolicy | `true` |
| `gatewayPolicy.name` | Имя ресурса GatewayPolicy | `gwin-gateway-policy` |
| `gatewayPolicy.allowZonalShift` | Разрешить переключение между зонами доступности | `false` |
| `gatewayPolicy.logs` | Настройки логирования | См. values.yaml |
| `gatewayPolicy.autoScale` | Настройки автомасштабирования | См. values.yaml |
| `gatewayPolicy.zone` | Управление трафиком по зонам | См. values.yaml |

### GatewayPolicy

Вместо использования аннотаций для настройки Gateway рекомендуется использовать `GatewayPolicy`, где это возможно. GatewayPolicy предоставляет структурированный способ настройки параметров Gateway.

Поддерживаемые настройки в GatewayPolicy:
- `allowZonalShift` - разрешить переключение между зонами доступности
- `subnets` - список подсетей для размещения балансировщика
- `securityGroups` - список групп безопасности
- `logs` - настройки логирования (logGroupID, disable, discardRule)
- `autoScale` - настройки автомасштабирования (minZoneSize, maxSize)
- `zone` - управление трафиком по зонам (receiveTraffic)
- `listeners` - настройки для всех слушателей (http, rbac)
- `listener` - настройки для конкретных слушателей

Полный список доступных настроек см. в [документации Yandex Cloud GatewayPolicy](https://yandex.cloud/ru/docs/managed-kubernetes/gwin-ref/gatewaypolicy#gateway).

Пример GatewayPolicy:

```yaml
gatewayPolicy:
  enabled: true
  name: gwin-gateway-policy
  allowZonalShift: false
  logs:
    logGroupID: "your-log-group-id"
    disable: false
    discardRule:
      "some-rule":
        httpCodes: [404, 500]
        httpCodeIntervals: ["HTTP_4XX", "HTTP_5XX"]
        grpcCodes: ["INTERNAL", "UNIMPLEMENTED"]
        discardPercent: 10
  autoScale:
    minZoneSize: 1
    maxSize: 6
  zone:
    "ru-central1-a":
      receiveTraffic: true
    "ru-central1-b":
      receiveTraffic: false
```

### Аннотации Gateway

Аннотации Gateway используются только для настроек, которые нельзя перенести в GatewayPolicy. Полный список доступных аннотаций см. в [документации Yandex Cloud](https://yandex.cloud/ru/docs/managed-kubernetes/gwin-ref/gateway).

## Примеры

### Базовая установка

```yaml
ycCertificate:
  enabled: true
  name: "yc-certificate-example"
  certificateID: "cert-abc123"

gateway:
  enabled: true
  name: "gwin-gateway"
  gatewayClassName: "gwin-default"
  listeners:
    - name: http
      hostname: "*.example.com"
      port: 80
      protocol: HTTP
```

### С Terraform

```hcl
resource "helm_release" "gwin_resources" {
  name      = "gwin-resources"
  chart     = "./helm-charts/gwin-resources"
  namespace = "gwin-system"

  values = [
    yamlencode({
      ycCertificate = {
        name          = "yc-certificate-${local.dns_zone_name}"
        certificateID = data.yandex_cm_certificate.le-certificate.id
      }
      gateway = {
        name = "gwin-gateway"
        annotations = {}  # Используйте GatewayPolicy вместо аннотаций
        listeners = [
          {
            name     = "http"
            hostname = "podinfo.${var.dns_zone}"
            port     = 80
            protocol = "HTTP"
          }
        ]
      }
      gatewayPolicy = {
        enabled = true
        name = "gwin-gateway-policy"
        allowZonalShift = false
        logs = {
          logGroupID = data.yandex_logging_group.default.id
          disable = false
          discardRule = {
            "some-rule" = {
              httpCodes = [404, 500]
              httpCodeIntervals = ["HTTP_4XX", "HTTP_5XX"]
              grpcCodes = ["INTERNAL", "UNIMPLEMENTED"]
              discardPercent = 10
            }
          }
        }
        autoScale = {
          minZoneSize = 1
          maxSize = 6
        }
        zone = {
          "ru-central1-a" = {
            receiveTraffic = true
          }
        }
      }
    })
  ]
}
```

## Создаваемые ресурсы

Этот чарт создает следующие ресурсы Kubernetes:

- `YCCertificate` (gwin.yandex.cloud/v1) - Ссылка на сертификат из Yandex Cloud Certificate Manager
- `Gateway` (gateway.networking.k8s.io/v1) - Ресурс Gateway API для настройки ALB
- `GatewayPolicy` (gwin.yandex.cloud/v1) - Политика для настройки параметров Gateway

## Документация

- [Документация Yandex Cloud gwin Gateway](https://yandex.cloud/ru/docs/managed-kubernetes/gwin-ref/gateway)
- [Документация Yandex Cloud gwin GatewayPolicy](https://yandex.cloud/ru/docs/managed-kubernetes/gwin-ref/gatewaypolicy#gateway)
- [Спецификация Gateway API](https://gateway-api.sigs.k8s.io/)
