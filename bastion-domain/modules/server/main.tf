resource "hcloud_server" "this" {
  name        = var.name
  location    = var.location
  image       = var.image
  server_type = var.server_type
  ssh_keys    = [var.ssh_key_name]
  user_data   = var.user_data
  labels      = var.labels

  public_net {
    ipv4_enabled = var.ipv4_enabled
    ipv6_enabled = var.ipv6_enabled
  }

  network {
    subnet_id = var.subnet_id
    ip        = var.private_ip
  }

  # Preserve manually completed cloud-init/NAT/DNS configuration on existing nodes.
  # The configured user_data still applies when a server is newly created.
  lifecycle {
    ignore_changes = [user_data]
  }
}
