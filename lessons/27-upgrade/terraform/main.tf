module "kube" {
  source = "../../../modules/terraform-yc-kubernetes"

  cluster_name = "k8s-${local.lesson_number}"

  release_channel = var.k8s_release_channel
  cluster_version = var.k8s_version

  network_id           = data.yandex_vpc_network.default.id
  cluster_ipv4_range   = "10.10.0.0/16"
  service_ipv4_range   = "172.17.0.0/16"
  enable_cilium_policy = true

  enable_oslogin_or_ssh_keys = {
    enable-oslogin = "false"
    ssh-keys       = "yc-user:${trimspace(file("/home/yc-user/.ssh/id_ed25519.pub"))}"
  }

  master_locations = [
    {
      zone      = var.k8s_master_zone
      subnet_id = data.yandex_vpc_subnet.k8s_master_subnet.id
    }
  ]

  master_maintenance_windows = [
    {
      day        = "monday"
      start_time = "17:00"
      duration   = "1h"
    }
  ]

  node_groups = {
    "yc-k8s-ng-${local.lesson_number}-01" = {
      description = "Kubernetes nodes group lesson-${local.lesson_number}-01 with fixed size"
      node_cores  = 2
      node_memory = 4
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
      maintenance_windows = [
        {
          day        = "monday"
          start_time = "19:00"
          duration   = "1h"
        }
      ]
    }
    "yc-k8s-ng-demo-${local.lesson_number}-01" = {
      description = "Kubernetes nodes group lesson-${local.lesson_number}-01 with fixed size"
      node_cores  = 2
      node_memory = 4
      fixed_scale = {
        size = 2
      }
      nat = false
      # Используем k8s-nodes подсети для node groups
      node_locations = [
        for zone, subnet_id in local.k8s_nodes_subnets : {
          zone      = zone
          subnet_id = subnet_id
        }
      ]
      maintenance_windows = [
        {
          day        = "monday"
          start_time = "20:00"
          duration   = "1h"
        }
      ]
      node_taints = [
        "demo=true:NoSchedule"
      ]
      node_labels = {
        role = "demo"
      }
    }
  }
}
