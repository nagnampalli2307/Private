output "bastion_public_ipv4" {
  description = "Public IPv4 address of the bastion."
  value       = module.bastion.public_ipv4
}

output "bastion_private_ipv4" {
  value = module.bastion.private_ipv4
}

output "app_private_ipv4" {
  value = module.app.private_ipv4
}

output "load_balancer_public_ipv4" {
  description = "Public IPv4 address to use for HTTP access."
  value       = module.loadbalancer.public_ipv4
}

output "load_balancer_private_ipv4" {
  value = module.loadbalancer.private_ipv4
}

output "load_balancer_http_url" {
  value = "http://${module.loadbalancer.public_ipv4}"
}

output "ssh_via_bastion_command" {
  description = "Run this from your local machine after configuring your SSH key."
  value       = "ssh -J root@${module.bastion.public_ipv4} root@${module.app.private_ipv4}"
}

output "ssh_config_example" {
  value = <<-EOT
    Host hetzner-bastion
      HostName ${module.bastion.public_ipv4}
      User root
      IdentityFile ~/.ssh/YOUR_PRIVATE_KEY

    Host hetzner-app
      HostName ${module.app.private_ipv4}
      User root
      IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
      ProxyJump hetzner-bastion
  EOT
}

output "admin_ssh_firewall_status" {
  value = var.admin_cidr == "" ? "DISABLED: set admin_cidr before connecting to bastion" : "Enabled for ${var.admin_cidr}"
}

output "nameservers" {
  description = "Set these at your domain registrar."
  value       = module.dns.nameservers
}
