resource "hcloud_firewall" "bastion" {
  name = "${var.name_prefix}-bastion-fw"

  dynamic "rule" {
    for_each = var.admin_cidr == "" ? [] : [var.admin_cidr]
    content {
      direction  = "in"
      protocol   = "tcp"
      port       = "22"
      source_ips = [rule.value]
    }
  }

  rule {
    direction       = "out"
    protocol        = "tcp"
    port            = "1-65535"
    destination_ips = ["0.0.0.0/0"]
  }

  rule {
    direction       = "out"
    protocol        = "udp"
    port            = "1-65535"
    destination_ips = ["0.0.0.0/0"]
  }

  rule {
    direction       = "out"
    protocol        = "icmp"
    destination_ips = ["0.0.0.0/0"]
  }

  apply_to {
    label_selector = "role=bastion"
  }
}

resource "hcloud_firewall" "app" {
  name = "${var.name_prefix}-app-fw"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["${var.bastion_ip}/32"]
  }

  # Only the private Load Balancer interface can reach the web service.
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["${var.load_balancer_ip}/32"]
  }

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "8080"
    source_ips = ["${var.load_balancer_ip}/32"]
  }

  rule {
    direction       = "out"
    protocol        = "tcp"
    port            = "1-65535"
    destination_ips = ["0.0.0.0/0"]
  }

  rule {
    direction       = "out"
    protocol        = "udp"
    port            = "1-65535"
    destination_ips = ["0.0.0.0/0"]
  }

  rule {
    direction       = "out"
    protocol        = "icmp"
    destination_ips = ["0.0.0.0/0"]
  }

  apply_to {
    label_selector = "role=app"
  }
}
