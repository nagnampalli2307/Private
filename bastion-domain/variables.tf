variable "hcloud_token" {
  description = "Hetzner Cloud API token. Supply via TF_VAR_hcloud_token."
  type        = string
  sensitive   = true
}

variable "ssh_key_name" {
  description = "Exact name of the existing SSH key in this Hetzner Cloud project."
  type        = string
}

variable "admin_cidr" {
  description = "Your public IPv4 CIDR allowed to SSH to bastion, e.g. 203.0.113.10/32. Empty disables inbound SSH until configured."
  type        = string
  default     = ""

  validation {
    condition     = var.admin_cidr == "" || can(cidrhost(var.admin_cidr, 0))
    error_message = "admin_cidr must be a valid CIDR, for example 203.0.113.10/32, or an empty string."
  }
}

variable "name_prefix" {
  description = "Prefix used for resource names."
  type        = string
  default     = "private-app"
}

variable "domain" {
  description = "Domain that points to the Load Balancer."
  type        = string
  default     = "nagarjuna.space"
}

variable "enable_https" {
  description = "Set true only after the registrar uses Hetzner's nameservers."
  type        = bool
  default     = false
}
