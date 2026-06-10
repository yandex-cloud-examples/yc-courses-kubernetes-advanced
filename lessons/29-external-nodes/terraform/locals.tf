locals {
  # lesson number
  lesson_number = "29"
  # lesson number integer
  lesson_number_int = tonumber(local.lesson_number)
  # VPC Network name
  k8s_network_name = "default"
  # k8s_master_subnet_name = "${local.k8s_network_name}-${get_env(YC_ZONE, "null")}"
  k8s_master_subnet_name = "${local.k8s_network_name}-${var.k8s_master_zone}"
  # Namespaces для практики урока
  namespaces = {
    demo = {
      name   = "demo"
      labels = {}
    }
  }
  # Map of zone to k8s nodes subnet ID
  k8s_nodes_subnets = {
    "ru-central1-a" = yandex_vpc_subnet.k8s_nodes_ru_central1_a.id
    "ru-central1-b" = yandex_vpc_subnet.k8s_nodes_ru_central1_b.id
    "ru-central1-d" = yandex_vpc_subnet.k8s_nodes_ru_central1_d.id
  }
  # Subnet for external Kubernetes nodes (not managed node groups)
  external_nodes_subnet_id = yandex_vpc_subnet.external_nodes.id
}