output "network_id" {
  value = hcloud_network.this.id
}

output "subnets" {
  value = hcloud_network_subnet.this
}
