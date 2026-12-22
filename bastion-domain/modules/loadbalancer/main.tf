resource "hcloud_load_balancer" "this" {
  name               = var.name
  load_balancer_type = var.load_balancer_type
  location           = var.location

  algorithm {
    type = "round_robin"
  }
}

resource "hcloud_load_balancer_network" "private" {
  load_balancer_id = hcloud_load_balancer.this.id
  subnet_id        = var.subnet_id
  ip               = var.private_ip
}

resource "hcloud_load_balancer_target" "app" {
  type             = "server"
  load_balancer_id = hcloud_load_balancer.this.id
  server_id        = var.target_server_id
  use_private_ip   = true

  depends_on = [hcloud_load_balancer_network.private]
}

resource "hcloud_load_balancer_service" "http" {
  count = var.enable_https ? 0 : 1

  load_balancer_id = hcloud_load_balancer.this.id
  protocol         = "http"
  listen_port      = var.listen_port
  destination_port = var.destination_port

  health_check {
    protocol = "http"
    port     = var.destination_port
    interval = 15
    timeout  = 10
    retries  = 3

    http {
      path         = "/"
      status_codes = ["200", "301", "302"]
    }
  }

  depends_on = [hcloud_load_balancer_target.app]
}

resource "hcloud_load_balancer_service" "apache" {
  load_balancer_id = hcloud_load_balancer.this.id
  protocol         = "http"
  listen_port      = var.apache_port
  destination_port = var.apache_port

  health_check {
    protocol = "http"
    port     = var.apache_port
    interval = 15
    timeout  = 10
    retries  = 3

    http {
      path         = "/"
      status_codes = ["200", "301", "302"]
    }
  }

  depends_on = [hcloud_load_balancer_target.app]
}

# Port 443 ends TLS here; port 80 is redirected to HTTPS.
resource "hcloud_load_balancer_service" "https" {
  count = var.enable_https ? 1 : 0

  load_balancer_id = hcloud_load_balancer.this.id
  protocol         = "https"
  listen_port      = 443
  destination_port = var.destination_port

  http {
    certificates  = [var.certificate_id]
    redirect_http = true
  }

  health_check {
    protocol = "http"
    port     = var.destination_port
    interval = 15
    timeout  = 10
    retries  = 3

    http {
      path         = "/"
      status_codes = ["200", "301", "302"]
    }
  }

  depends_on = [hcloud_load_balancer_target.app]
}
