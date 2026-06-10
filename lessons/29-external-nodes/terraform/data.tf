data "yandex_client_config" "client" {}

data "yandex_vpc_network" "default" {
  name = local.k8s_network_name
}

data "yandex_vpc_subnet" "k8s_master_subnet" {
  name = local.k8s_master_subnet_name
}

data "yandex_compute_instance" "toolbox" {
  name = "yc-toolbox"
}

data "yandex_vpc_subnet" "toolbox_subnet" {
  subnet_id = data.yandex_compute_instance.toolbox.network_interface[0].subnet_id
}
