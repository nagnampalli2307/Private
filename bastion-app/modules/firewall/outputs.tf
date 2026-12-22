output "bastion_firewall_id" {
  value = hcloud_firewall.bastion.id
}

output "app_firewall_id" {
  value = hcloud_firewall.app.id
}
