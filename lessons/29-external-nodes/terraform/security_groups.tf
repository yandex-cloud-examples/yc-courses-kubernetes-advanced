# SG для external-узлов:
# - control plane -> external: :22/:10250
# - external -> control plane: :443
# - external <-> managed: node-to-node dataplane (Cilium tunnel)
# - egress в интернет для pull образов и служебных загрузок.
resource "yandex_vpc_security_group" "external_nodes" {
  name        = "k8s-${local.lesson_number}-external-nodes"
  description = "Security group for external nodes (control plane + dataplane + internet egress)"
  network_id  = data.yandex_vpc_network.default.id

  ingress {
    description    = "SSH from control plane subnet (provisionBySsh)"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = data.yandex_vpc_subnet.k8s_master_subnet.v4_cidr_blocks
  }

  ingress {
    description    = "SSH from yc-toolbox subnet (semi: maintainer, scp kubeconfig)"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = data.yandex_vpc_subnet.toolbox_subnet.v4_cidr_blocks
  }

  ingress {
    description    = "Kubelet API from control plane subnet (kubectl exec/logs)"
    protocol       = "TCP"
    port           = 10250
    v4_cidr_blocks = data.yandex_vpc_subnet.k8s_master_subnet.v4_cidr_blocks
  }

  ingress {
    description = "Dataplane from managed node subnets"
    protocol    = "ANY"
    v4_cidr_blocks = concat(
      yandex_vpc_subnet.k8s_nodes_ru_central1_a.v4_cidr_blocks,
      yandex_vpc_subnet.k8s_nodes_ru_central1_b.v4_cidr_blocks,
      yandex_vpc_subnet.k8s_nodes_ru_central1_d.v4_cidr_blocks
    )
  }

  egress {
    description    = "To control plane API :443"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = data.yandex_vpc_subnet.k8s_master_subnet.v4_cidr_blocks
  }

  egress {
    description = "Dataplane to managed node subnets"
    protocol    = "ANY"
    v4_cidr_blocks = concat(
      yandex_vpc_subnet.k8s_nodes_ru_central1_a.v4_cidr_blocks,
      yandex_vpc_subnet.k8s_nodes_ru_central1_b.v4_cidr_blocks,
      yandex_vpc_subnet.k8s_nodes_ru_central1_d.v4_cidr_blocks
    )
  }

  egress {
    description    = "Outgoing internet for image pulls"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

# provisionBySsh: control plane подключается к auto-ВМ по SSH :22.
# kubectl exec/logs: API server обращается к kubelet external-узлов по :10250.
# Master по умолчанию не имеет egress в подсеть external nodes — добавляем отдельную SG.
resource "yandex_vpc_security_group" "master_external_nodes_cp_egress" {
  name        = "k8s-${local.lesson_number}-master-external-cp-egress"
  description = "Egress from MKS master to external nodes subnet (:22 SSH, :10250 kubelet)"
  network_id  = data.yandex_vpc_network.default.id

  egress {
    description       = "SSH to external nodes SG"
    protocol          = "TCP"
    port              = 22
    security_group_id = yandex_vpc_security_group.external_nodes.id
  }

  egress {
    description       = "Kubelet API to external nodes SG (kubectl exec/logs)"
    protocol          = "TCP"
    port              = 10250
    security_group_id = yandex_vpc_security_group.external_nodes.id
  }
}

# Dataplane для Cilium tunnel: трафик external-узлы -> managed node group.
# Без этого у external Pod могут быть таймауты до CoreDNS/сервисов на managed-узлах.
resource "yandex_vpc_security_group" "nodes_external_dataplane_ingress" {
  name        = "k8s-${local.lesson_number}-nodes-external-dataplane-ingress"
  description = "Ingress to managed nodes from external subnet for node-to-node dataplane"
  network_id  = data.yandex_vpc_network.default.id

  ingress {
    description       = "Allow node-to-node dataplane from external nodes SG"
    protocol          = "ANY"
    security_group_id = yandex_vpc_security_group.external_nodes.id
  }

  egress {
    description       = "Allow node-to-node dataplane to external nodes SG"
    protocol          = "ANY"
    security_group_id = yandex_vpc_security_group.external_nodes.id
  }
}
