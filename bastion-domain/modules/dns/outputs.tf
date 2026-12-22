output "nameservers" {
  value = hcloud_zone.this.authoritative_nameservers.assigned
}

output "certificate_id" {
  value = one(hcloud_managed_certificate.this[*].id)
}
