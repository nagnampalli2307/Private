variable "hcloud_token" {
  type        = string
  sensitive   = true
  description = "Hetzner Cloud API token"
}

variable "location" {
  type        = string
  default     = "hel1"
  description = "Hetzner Cloud location (e.g., fsn1, nbg1, hel1)"
}

variable "network_zone" {
  type        = string
  default     = "eu-central"
  description = "Hetzner Cloud network zone matching the server location"
}

variable "server_type" {
  type        = string
  default     = "cx23"
  description = "Hetzner Cloud server type"
}

variable "image" {
  type        = string
  default     = "ubuntu-24.04"
  description = "OS image name"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key string for server access"
}
