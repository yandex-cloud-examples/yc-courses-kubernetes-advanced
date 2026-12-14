locals {
  # lesson number
  lesson_number = "25"
  # lesson number integer
  lesson_number_int = tonumber(local.lesson_number)
  # VPC Network name
  k8s_network_name       = "default"
  # k8s_master_subnet_name = "${local.k8s_network_name}-${get_env(YC_ZONE, "null")}"
  k8s_master_subnet_name = "${local.k8s_network_name}-${var.k8s_master_zone}"
  # DNS zone name (with dots replaced by dashes, trailing dot removed)
  dns_zone_name = replace(trimsuffix(var.dns_zone, "."), ".", "-")
  # Namespaces для практики урока
  namespaces = {
    demo = {
      name = "demo"
      labels = { }
    }
    service_tuning = {
      name = "service-tuning"
      labels = {
        "pod-security.kubernetes.io/enforce" = "privileged"
      }
    }
  }
  # Map of zone to k8s nodes subnet ID
  k8s_nodes_subnets = {
    "ru-central1-a" = yandex_vpc_subnet.k8s_nodes_ru_central1_a.id
    "ru-central1-e" = yandex_vpc_subnet.k8s_nodes_ru_central1_e.id
    "ru-central1-d" = yandex_vpc_subnet.k8s_nodes_ru_central1_d.id
  }
}