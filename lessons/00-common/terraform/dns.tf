resource "yandex_dns_zone" "zone" {
  name        = local.dns_zone_name
  description = "DNS public zone"
  zone        = "${var.dns_zone}."

  public = true
}

# пример записи для yc-toolbox
resource "yandex_dns_recordset" "recordset" {
  zone_id = yandex_dns_zone.zone.id
  name    = "yc-toolbox"
  type    = "A"
  ttl     = 3600
  data    = [data.yandex_compute_instance.toolbox.network_interface[0].nat_ip_address]
}