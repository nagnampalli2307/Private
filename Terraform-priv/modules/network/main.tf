resource "hcloud_network" "this" {
  name     = var.network_name
  ip_range = var.ip_range
  labels   = var.labels
}

resource "hcloud_network_subnet" "this" {
  for_each = var.subnets

  network_id   = hcloud_network.this.id
  type         = each.value.type
  network_zone = each.value.network_zone
  ip_range     = each.value.ip_range
}
