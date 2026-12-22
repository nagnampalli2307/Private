output "id" {
  value = hcloud_load_balancer.this.id
}

output "public_ipv4" {
  value = hcloud_load_balancer.this.ipv4
}

output "private_ipv4" {
  value = hcloud_load_balancer_network.private.ip
}
