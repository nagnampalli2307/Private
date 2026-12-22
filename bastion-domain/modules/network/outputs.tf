output "network_id" {
  value = hcloud_network.private.id
}

output "bastion_subnet_id" {
  value = hcloud_network_subnet.bastion.id
}

output "app_subnet_id" {
  value = hcloud_network_subnet.app.id
}

output "loadbalancer_subnet_id" {
  value = hcloud_network_subnet.loadbalancer.id
}
