# # Install namespaces Helm chart
# resource "helm_release" "namespaces" {
#   name             = "namespaces"
#   chart            = "${path.module}/../../../helm-charts/namespaces"
#   namespace        = "default"
#   create_namespace = false  # Use default namespace
#   upgrade_install  = false

#   values = [
#     templatefile("${path.module}/helm-values/namespaces.yaml", {
#       namespaces = local.namespaces
#     })
#   ]

#   depends_on = [
#     module.kube
#   ]
# }
