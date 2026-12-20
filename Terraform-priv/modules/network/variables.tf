variable "network_name" {
  type = string
}

variable "ip_range" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "subnets" {
  type = map(object({
    type         = string
    network_zone = string
    ip_range     = string
  }))
  description = "Map of subnets to create inside the private network"
}
