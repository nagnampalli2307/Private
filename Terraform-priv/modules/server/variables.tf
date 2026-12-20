variable "name" {
  type = string
}

variable "server_type" {
  type = string
}

variable "image" {
  type = string
}

variable "location" {
  type = string
}

variable "ssh_key_ids" {
  type = list(number)
}

variable "network_id" {
  type = number
}

variable "subnet_ready" {
  type        = string
  description = "Pass subnet ID to ensure subnet exists before attaching NIC"
}

variable "private_ip" {
  type        = string
  default     = null
  description = "Optional static IP inside the subnet; null lets Hetzner auto-assign"
}

variable "labels" {
  type    = map(string)
  default = {}
}
