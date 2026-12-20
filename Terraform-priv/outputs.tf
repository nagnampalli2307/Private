output "network_id" {
  value = module.network.network_id
}

output "subnet_ids" {
  value = { for k, v in module.network.subnets : k => v.id }
}

output "server_public_ipv4" {
  value = module.server.public_ipv4
}

output "server_private_ip" {
  value = module.server.private_ip
}
