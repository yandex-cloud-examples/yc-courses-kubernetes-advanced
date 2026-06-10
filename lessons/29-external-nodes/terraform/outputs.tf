output "kube_cluster_id" {
  description = "Kubernetes cluster ID."
  value       = try(module.kube.cluster_id, null)
}

output "kube_cluster_name" {
  description = "Kubernetes cluster name."
  value       = try(module.kube.cluster_name, null)
}

output "external_cluster_cmd_str" {
  description = "Connection string to external Kubernetes cluster."
  value       = try(module.kube.external_cluster_cmd, null)
}

output "internal_cluster_cmd_str" {
  description = "Connection string to internal Kubernetes cluster."
  value       = try(module.kube.internal_cluster_cmd, null)
}

output "node_account_name" {
  description = "IAM node account name"
  value       = module.kube.node_account_name
}

output "service_account_name" {
  description = "IAM service account name"
  value       = module.kube.service_account_name
}

output "external_nodes_subnet_id" {
  description = "Subnet ID for external Kubernetes nodes"
  value       = yandex_vpc_subnet.external_nodes.id
}

output "external_nodes_subnet_cidr" {
  description = "CIDR block of the external nodes subnet"
  value       = yandex_vpc_subnet.external_nodes.v4_cidr_blocks[0]
}

output "external_nodes_subnet_name" {
  description = "Subnet name for external Kubernetes nodes"
  value       = yandex_vpc_subnet.external_nodes.name
}

output "external_node_semi_internal_ip" {
  description = "Internal IP of the external node VM for semi-automatic installation (External NodeGroup spec.ips)"
  value       = module.external_node.internal_ip[0]
}

output "external_node_semi_instance_id" {
  description = "Compute instance ID of the external node VM (semi-automatic installation)"
  value       = module.external_node.instance_id[0]
}

output "external_node_semi_fqdn" {
  description = "FQDN of the external node VM (semi-automatic installation)"
  value       = module.external_node.fqdn[0]
}

output "external_node_semi_name" {
  description = "Compute instance name of the external node VM for semi-automatic installation (for yc compute ssh)"
  value       = "k8s-${local.lesson_number}-external-node-semi"
}

output "external_node_semi_ssh_cmd" {
  description = "SSH command to connect to the external node (semi-automatic installation) from the same VPC (e.g. yc-toolbox)"
  value       = "ssh yc-user@${module.external_node.internal_ip[0]}"
}

output "external_node_auto_internal_ip" {
  description = "Internal IP of the external node VM for automatic SSH provisioning (External NodeGroup spec.ips)"
  value       = module.external_node_auto.internal_ip[0]
}

output "external_node_auto_instance_id" {
  description = "Compute instance ID of the external node VM (automatic installation)"
  value       = module.external_node_auto.instance_id[0]
}

output "external_node_auto_fqdn" {
  description = "FQDN of the external node VM (automatic installation)"
  value       = module.external_node_auto.fqdn[0]
}

output "external_node_auto_name" {
  description = "Compute instance name of the external node VM for automatic installation (for yc compute ssh)"
  value       = "k8s-${local.lesson_number}-external-node-auto"
}

output "external_node_auto_ssh_cmd" {
  description = "SSH command to connect to the external node (automatic installation) from the same VPC (e.g. yc-toolbox)"
  value       = "ssh yc-user@${module.external_node_auto.internal_ip[0]}"
}
