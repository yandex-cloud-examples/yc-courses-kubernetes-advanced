# Примеры конфигурации podinfo-rollout

Этот документ содержит примеры конфигурации для различных сценариев использования чарта `podinfo-rollout`.

## Доступные примеры

### 1. Rollout с Canary стратегией

#### `values-rollout-canary-ingress.yaml` - Rollout + Canary + Ingress
Использует Argo Rollouts с Canary стратегией и Kubernetes Ingress для маршрутизации трафика.

**Особенности:**
- Rollout с постепенным развертыванием (20% → 40% → 60% → 80% → 100%)
- Сервисы `podinfo-stable` и `podinfo-canary` создаются автоматически
- Ingress указывает на `podinfo-stable` сервис
- HTTPRoute не используется

**Использование:**
```bash
helm install podinfo-rollout . -f values-rollout-canary-ingress.yaml \
  --set ingress.hosts[0].host=podinfo.example.com \
  --set ingress.tls[0].hosts[0]=podinfo.example.com
```

#### `values-rollout-canary-httproute.yaml` - Rollout + Canary + HTTPRoute
Использует Argo Rollouts с Canary стратегией и Gateway API HTTPRoute для маршрутизации трафика.

**Особенности:**
- Rollout с постепенным развертыванием
- Сервисы `podinfo-stable` и `podinfo-canary` создаются автоматически
- HTTPRoute распределяет трафик между сервисами (90% stable, 10% canary)
- Ingress отключен

**Использование:**
```bash
helm install podinfo-rollout . \
  -f values-rollout-canary-httproute.yaml \
  --set httpRoutes[0].hostnames[0]=podinfo.example.com \
  --set httpRoutes[1].hostnames[0]=podinfo.example.com
```

### 2. Rollout с Blue-Green стратегией

#### `values-rollout-bluegreen-ingress.yaml` - Rollout + Blue-Green + Ingress
Использует Argo Rollouts с Blue-Green стратегией и Kubernetes Ingress.

**Особенности:**
- Rollout с Blue-Green развертыванием
- Сервисы `podinfo-active` и `podinfo-preview` создаются автоматически
- Ingress указывает на `podinfo-active` сервис
- Требуется ручное продвижение через `kubectl argo rollouts promote`

**Использование:**
```bash
helm install podinfo-rollout . -f values-rollout-bluegreen-ingress.yaml \
  --set ingress.hosts[0].host=podinfo.example.com \
  --set ingress.tls[0].hosts[0]=podinfo.example.com
```

#### `values-rollout-bluegreen-httproute.yaml` - Rollout + Blue-Green + HTTPRoute
Использует Argo Rollouts с Blue-Green стратегией и Gateway API HTTPRoute.

**Особенности:**
- Rollout с Blue-Green развертыванием
- Сервисы `podinfo-active` и `podinfo-preview` создаются автоматически
- HTTPRoute указывает на `podinfo-active` сервис (100% трафика)
- Требуется ручное продвижение через `kubectl argo rollouts promote`

**Использование:**
```bash
helm install podinfo-rollout . \
  -f values-rollout-bluegreen-httproute.yaml \
  --set httpRoutes[0].hostnames[0]=podinfo.example.com \
  --set httpRoutes[1].hostnames[0]=podinfo.example.com
```

### 3. Deployment (без Rollout)

#### `values-deployment-ingress.yaml` - Deployment + Ingress
Использует стандартный Kubernetes Deployment с Ingress.

**Особенности:**
- Стандартный Deployment (без Argo Rollouts)
- Один Service `podinfo` создается автоматически
- Ingress указывает на основной Service
- HTTPRoute не используется

**Использование:**
```bash
helm install podinfo-rollout . -f values-deployment-ingress.yaml \
  --set ingress.hosts[0].host=podinfo.example.com \
  --set ingress.tls[0].hosts[0]=podinfo.example.com
```

#### `values-deployment-httproute.yaml` - Deployment + HTTPRoute
Использует стандартный Kubernetes Deployment с Gateway API HTTPRoute.

**Особенности:**
- Стандартный Deployment (без Argo Rollouts)
- Один Service `podinfo` создается автоматически
- HTTPRoute указывает на основной Service (100% трафика)
- Ingress отключен

**Использование:**
```bash
helm install podinfo-rollout . \
  -f values-deployment-httproute.yaml \
  --set httpRoutes[0].hostnames[0]=podinfo.example.com \
  --set httpRoutes[1].hostnames[0]=podinfo.example.com
```

## Сравнение сценариев

| Сценарий | Workload | Стратегия | Маршрутизация | Сервисы |
|----------|----------|-----------|---------------|---------|
| `values-rollout-canary-ingress.yaml` | Rollout | Canary | Ingress | stable, canary |
| `values-rollout-canary-httproute.yaml` | Rollout | Canary | HTTPRoute | stable, canary |
| `values-rollout-bluegreen-ingress.yaml` | Rollout | Blue-Green | Ingress | active, preview |
| `values-rollout-bluegreen-httproute.yaml` | Rollout | Blue-Green | HTTPRoute | active, preview |
| `values-deployment-ingress.yaml` | Deployment | - | Ingress | основной |
| `values-deployment-httproute.yaml` | Deployment | - | HTTPRoute | основной |

## Настройка перед использованием

### Для Ingress примеров:
1. Убедитесь, что Ingress Controller установлен (например, NGINX)
2. Обновите `ingress.className` в values файле
3. Задайте имена хостов через `--set` при установке:
   ```bash
   --set ingress.hosts[0].host=podinfo.example.com
   --set ingress.tls[0].hosts[0]=podinfo.example.com
   ```
4. Настройте TLS сертификаты (cert-manager или вручную)

### Для HTTPRoute примеров:
1. Убедитесь, что Gateway API установлен
2. Создайте Gateway ресурс (например, `gwin-gateway`)
3. Обновите `httpRoutes[].parentRefs` с именем вашего Gateway
4. Обновите `httpRoutes[].hostnames` с вашим доменом
5. Передайте hostnames через `--set` при установке

### Для Rollout примеров:
1. Убедитесь, что Argo Rollouts controller установлен
2. Установите плагин `kubectl-argo-rollouts` для управления

## Примечания

- Все примеры используют базовые настройки ресурсов и могут быть адаптированы под ваши нужды
- Для production использования рекомендуется настроить HPA, PDB и мониторинг
- При использовании HTTPRoute с Rollout сервисы (stable/canary или active/preview) обязательны для распределения трафика
- При использовании Ingress с Rollout сервисы также создаются, но Ingress указывает только на основной сервис (stable для canary, active для blue-green)

