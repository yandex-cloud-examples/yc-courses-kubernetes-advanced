# Полуавтоматическая установка: maintainer и kubeconfig вручную на ВМ.
# После apply — External NodeGroup без provisionBySsh; kube.config из секрета на ВМ.
module "external_node" {
  source = "../../../modules/terraform-yc-compute-instance"

  name         = "k8s-${local.lesson_number}-external-node-semi"
  hostname     = "k8s-${local.lesson_number}-external-node-semi"
  zone         = var.k8s_master_zone
  image_family = "ubuntu-2404-lts"
  cores        = 2
  memory       = 4

  # Доступ с yc-toolbox по internal IP; cloud-config disable_root не требуется.
  enable_oslogin_or_ssh_keys = {
    ssh_user = "yc-user"
    ssh_key  = "/home/yc-user/.ssh/id_ed25519.pub"
  }

  network_interfaces = [{
    subnet_id          = local.external_nodes_subnet_id
    nat                = false # только internal IP
    security_group_ids = [yandex_vpc_security_group.external_nodes.id]
  }]

  boot_disk = {
    size = 30
    type = "network-ssd"
  }
}

# Автоматическая установка: кластер сам подключается по SSH (provisionBySsh + секрет с ключом).
# cloud_config — user-data по примеру из документации Yandex для ВМ в Compute Cloud:
# https://yandex.cloud/ru/docs/managed-kubernetes/operations/external-nodes-connect
module "external_node_auto" {
  source = "../../../modules/terraform-yc-compute-instance"

  name         = "k8s-${local.lesson_number}-external-node-auto"
  hostname     = "k8s-${local.lesson_number}-external-node-auto"
  zone         = var.k8s_master_zone
  image_family = "ubuntu-2404-lts"
  cores        = 2
  memory       = 4

  # Публичный ключ на ВМ для yc-user
  enable_oslogin_or_ssh_keys = {
    ssh_user = "yc-user"
    ssh_key  = "/home/yc-user/.ssh/id_ed25519.pub"
  }

  cloud_config = {
    disable_root = false # требование платформы для SSH provisionBySsh от имени root
    # публичный ключ на root для SSH provisionBySsh
    users = [{
      name                = "root"
      ssh_authorized_keys = [trimspace(file("/home/yc-user/.ssh/id_ed25519.pub"))]
    }]
    datasource = { Ec2 = { strict_id = false } }
    timezone   = "Europe/Moscow"
    ntp = {
      servers = ["ntp.yandex.net"]
    }
  }

  network_interfaces = [{
    subnet_id          = local.external_nodes_subnet_id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.external_nodes.id]
  }]

  boot_disk = {
    size = 30
    type = "network-ssd"
  }
}
