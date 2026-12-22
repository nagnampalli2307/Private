resource "hcloud_zone" "this" {
  name = var.domain
  mode = "primary"
}

# nagarjuna.space, www and apache all point to the Load Balancer.
resource "hcloud_zone_rrset" "a" {
  for_each = toset(["@", "www", "apache"])

  zone    = hcloud_zone.this.name
  name    = each.key
  type    = "A"
  ttl     = 300
  records = [{ value = var.load_balancer_ipv4 }]
}

# Free Let's Encrypt certificate, renewed by Hetzner.
# Created only after the registrar points to Hetzner's nameservers.
resource "hcloud_managed_certificate" "this" {
  count = var.enable_https ? 1 : 0

  name         = replace(var.domain, ".", "-")
  domain_names = [var.domain, "www.${var.domain}", "apache.${var.domain}"]

  depends_on = [hcloud_zone_rrset.a]
}
