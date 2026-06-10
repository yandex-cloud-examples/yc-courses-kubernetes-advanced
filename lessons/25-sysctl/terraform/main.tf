module "kube" {
  source = "../../../modules/terraform-yc-kubernetes"

  cluster_name = "k8s-${local.lesson_number}"

  network_id = data.yandex_vpc_network.default.id
  cluster_ipv4_range = "10.10.0.0/16"
  service_ipv4_range = "172.17.0.0/16"
  enable_cilium_policy = true

  enable_oslogin_or_ssh_keys = {
    enable-oslogin = "false"
    ssh-keys       = "yc-user:${trimspace(file("/home/yc-user/.ssh/id_ed25519.pub"))}"
  }

  # Логи мастер-узла (в т.ч. аудит) отправляются в Yandex Cloud Logging по умолчанию
  # переопределить параметры можно в блоке ниже
  # master_logging = {
  #   enabled                 = true
  #   enabled_kube_apiserver  = true
  #   enabled_autoscaler      = true
  #   enabled_events          = true
  #   enabled_audit           = true
  #   log_group_id            = data.yandex_logging_group.default.id
  # }

  master_locations = [
    {
      zone      = var.k8s_master_zone
      # Используем существующую подсеть default-${var.k8s_master_zone} для master
      # если будем переносить master в другую зону - нужно будет использовать local.k8s_nodes_subnets[var.k8s_master_zone]
      # subnet_id = local.k8s_nodes_subnets[var.k8s_master_zone]
      subnet_id = data.yandex_vpc_subnet.k8s_master_subnet.id
    }
  ]

  node_groups = {
    "yc-k8s-ng-${local.lesson_number}-01" = {
      description = "Kubernetes nodes group lesson-${local.lesson_number}-01 with fixed size scaling"
      node_cores    = 2
      node_memory   = 4
      fixed_scale = {
        size = 1
      }
      nat = false
      # Используем k8s-nodes подсети для node groups
      node_locations = [
        for zone, subnet_id in local.k8s_nodes_subnets : {
          zone      = zone
          subnet_id = subnet_id
        }
      ]
    }
    "yc-k8s-ng-${local.lesson_number}-sysctl-lab" = {
      description = "Experimental node group for node-level sysctl tuning in lesson-${local.lesson_number}"
      node_cores  = 2
      node_memory = 4
      fixed_scale = {
        size = 1
      }
      nat = false
      node_labels = {
        role = "sysctl-lab"
      }
      node_taints = [
        "node-role.kubernetes.io/sysctl-lab=true:NoSchedule"
      ]
      # Используем k8s-nodes подсети для node groups
      node_locations = [
        for zone, subnet_id in local.k8s_nodes_subnets : {
          zone      = zone
          subnet_id = subnet_id
        }
      ]
    }
  }
}
