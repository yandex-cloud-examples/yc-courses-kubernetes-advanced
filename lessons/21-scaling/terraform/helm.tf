# Install namespaces Helm chart
resource "helm_release" "namespaces" {
  name             = "namespaces"
  chart            = "${path.module}/../../../helm-charts/namespaces"
  namespace        = "default"
  create_namespace = false  # Use default namespace
  upgrade_install  = false

  values = [
    templatefile("${path.module}/helm-values/namespaces.yaml", {
      namespaces = local.namespaces
    })
  ]

  depends_on = [
    module.kube
  ]
}

# Install kube-prometheus-stack Helm chart
resource "helm_release" "kube-prometheus-stack" {
  name             = "kube-prometheus-stack"
  chart            = "${path.module}/../../../helm-charts/kube-prometheus-stack"
  namespace        = local.namespaces.monitoring.name
  create_namespace = false
  upgrade_install  = false

  values = [file("./helm-values/kube-prometheus-stack.yaml")]

  depends_on = [
    module.kube,
    helm_release.namespaces
  ]
}

# Install podinfo Helm chart
resource "helm_release" "podinfo" {
  name             = "podinfo"
  chart            = "${path.module}/../../../helm-charts/podinfo"
  namespace        = local.namespaces.application.name
  create_namespace = false
  upgrade_install  = false

  values = [file("./helm-values/podinfo.yaml")]

  depends_on = [
    module.kube,
    helm_release.namespaces,
    helm_release.kube-prometheus-stack
  ]
}
