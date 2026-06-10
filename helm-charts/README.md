# Обновление чартов

## Скачанные чарты из внешних репозиториев

### argo-rollouts

Чарт из Helm репозитория Argo.

**Текущая версия:** 2.40.5 (appVersion: v1.8.3)

```bash
cd ~/yc-k8s-advanced/helm-charts
# Убедитесь, что репозиторий добавлен
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

# Скачиваем и распаковываем
rm -rf ./argo-rollouts
helm pull argo/argo-rollouts --untar
```

### gwin-chart

Чарт из OCI репозитория Yandex Cloud Marketplace.

**Текущая версия:** v1.0.4

```bash
cd ~/yc-k8s-advanced/helm-charts
rm -rf ./gwin-chart
helm pull oci://cr.yandex/yc-marketplace/yandex-cloud/gwin/gwin-chart
tar xvf ./gwin-chart-v1.0.4.tgz
rm ./gwin-chart-v1.0.4.tgz
```

### kube-prometheus-stack

Чарт из Helm репозитория Prometheus Community.

**Текущая версия:** Проверьте актуальную версию в `helm-charts/kube-prometheus-stack/Chart.yaml`

```bash
cd ~/yc-k8s-advanced/helm-charts
# Убедитесь, что репозиторий добавлен
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Скачиваем и распаковываем
rm -rf ./kube-prometheus-stack
helm pull prometheus-community/kube-prometheus-stack --untar
```

### grafana-operator

Чарт из Helm репозитория Grafana.

**Текущая версия:** Проверьте актуальную версию в `helm-charts/grafana-operator/Chart.yaml`

```bash
cd ~/yc-k8s-advanced/helm-charts
# Убедитесь, что репозиторий добавлен
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Скачиваем и распаковываем
rm -rf ./grafana-operator
helm pull grafana/grafana-operator --untar
```

### kyverno

Чарт из Helm репозитория Kyverno.

**Текущая версия:** Проверьте актуальную версию в `helm-charts/kyverno/Chart.yaml`

```bash
cd ~/yc-k8s-advanced/helm-charts
# Убедитесь, что репозиторий добавлен
helm repo add kyverno https://kyverno.github.io/kyverno/
helm repo update

# Скачиваем и распаковываем
rm -rf ./kyverno
helm pull kyverno/kyverno --untar
```

### gatekeeper

Чарт из Helm репозитория Gatekeeper (OPA).

**Текущая версия:** Проверьте актуальную версию в `helm-charts/gatekeeper/Chart.yaml`

```bash
cd ~/yc-k8s-advanced/helm-charts
# Убедитесь, что репозиторий добавлен
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update

# Скачиваем и распаковываем
rm -rf ./gatekeeper
helm pull gatekeeper/gatekeeper --untar
```


## Локальные чарты

Следующие чарты разработаны или доработаны локально и не требуют обновления из внешних источников:

- `podinfo` - Доработан локально (базовый чарт из OCI репозитория GitHub Container Registry)
- `podinfo-rollout` - Доработан локально для поддержки Argo Rollouts (canary, blue-green)
- `gwin-resources` - Gateway и GatewayPolicy ресурсы для gwin
- `namespaces` - Управление namespace'ами
- `netshoot` - Network troubleshooting контейнер
- `grafana-instance` - Развертывание Grafana через Grafana Operator (Grafana CRD)
- `ciliumnetworkpolicy` - Универсальный чарт для создания CiliumNetworkPolicy ресурсов
- `k6` - Развертывание k6 для нагрузочного тестирования
- `nginx` - Развертывание Nginx
- `node-local-dns` - Node-local DNS cache для Kubernetes
- `servicemonitor` - Универсальный чарт для создания ServiceMonitor ресурсов для Prometheus