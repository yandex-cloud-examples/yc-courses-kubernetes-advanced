locals {
  folder_id      = var.folder_id == null ? data.yandex_client_config.client.folder_id : var.folder_id
  enable_oslogin = lookup(var.enable_oslogin_or_ssh_keys, "enable-oslogin", "false")
  ssh_key        = lookup(var.enable_oslogin_or_ssh_keys, "ssh_key", null)
  ssh_user       = lookup(var.enable_oslogin_or_ssh_keys, "ssh_user", null)

  agents_enabled = var.monitoring || var.backup

  base_packages = local.agents_enabled ? ["curl", "perl", "jq"] : []

  base_runcmd = compact([
    var.backup ? "curl 'https://storage.yandexcloud.net/backup-distributions/agent_installer.sh' | sudo bash" : "",
    var.monitoring ? "wget -O - https://monitoring.api.cloud.yandex.net/monitoring/v2/unifiedAgent/config/install.sh | bash" : "",
  ])

  additional_ssh_keys = coalesce(var.enable_oslogin_or_ssh_keys.additional_ssh_authorized_keys, [])

  base_ssh_users = local.ssh_key != null ? [{
    name                = coalesce(local.ssh_user, "default_user")
    sudo                = "ALL=(ALL) NOPASSWD:ALL"
    shell               = "/bin/bash"
    ssh_authorized_keys = concat([file(pathexpand(local.ssh_key))], local.additional_ssh_keys)
  }] : []

  merged_packages = concat(local.base_packages, coalesce(var.cloud_config.packages, []))
  merged_runcmd   = concat(local.base_runcmd, coalesce(var.cloud_config.runcmd, []))
  merged_users    = concat(local.base_ssh_users, coalesce(var.cloud_config.users, []))

  core_cloud_config = merge(
    length(local.merged_packages) > 0 ? { packages = local.merged_packages } : {},
    length(local.merged_runcmd) > 0 ? { runcmd = local.merged_runcmd } : {},
    length(local.merged_users) > 0 ? { users = local.merged_users } : {},
    var.cloud_config.disable_root != null ? { disable_root = var.cloud_config.disable_root } : {},
    var.cloud_config.datasource != null ? { datasource = var.cloud_config.datasource } : {},
    var.cloud_config.timezone != null ? { timezone = var.cloud_config.timezone } : {},
    var.cloud_config.ntp != null ? { ntp = var.cloud_config.ntp } : {},
    length(coalesce(var.cloud_config.write_files, [])) > 0 ? { write_files = var.cloud_config.write_files } : {},
  )

  merged_cloud_config_object = merge(
    local.core_cloud_config,
    coalesce(var.cloud_config.overrides, {}),
  )

  resolved_cloud_config = var.cloud_config_override != null ? var.cloud_config_override : (
    length(local.merged_cloud_config_object) > 0 ? "#cloud-config\n${yamlencode(local.merged_cloud_config_object)}" : ""
  )

  instance_metadata = merge(
    var.custom_metadata,
    var.serial_port_enable ? { "serial-port-enable" = "1" } : {},
    local.resolved_cloud_config != "" ? { "user-data" = local.resolved_cloud_config } : {},
    local.enable_oslogin == "true" ? { "enable-oslogin" = local.enable_oslogin } : {},
  )
}
