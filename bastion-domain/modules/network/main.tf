resource "hcloud_network" "private" {
  name     = "${var.name_prefix}-network"
  ip_range = var.network_cidr
}

# Sends all internet-bound traffic from the private network to the bastion (NAT).
resource "hcloud_network_route" "default_egress" {
  network_id  = hcloud_network.private.id
  destination = "0.0.0.0/0"
  gateway     = var.nat_gateway_ip
}

resource "hcloud_network_subnet" "bastion" {
  type         = "cloud"
  network_id   = hcloud_network.private.id
  network_zone = var.network_zone
  ip_range     = var.bastion_cidr
}

resource "hcloud_network_subnet" "app" {
  type         = "cloud"
  network_id   = hcloud_network.private.id
  network_zone = var.network_zone
  ip_range     = var.app_cidr
}

resource "hcloud_network_subnet" "loadbalancer" {
  type         = "cloud"
  network_id   = hcloud_network.private.id
  network_zone = var.network_zone
  ip_range     = var.loadbalancer_cidr
}
