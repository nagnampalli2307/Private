variable "name" { type = string }
variable "location" { type = string }
variable "load_balancer_type" { type = string }
variable "subnet_id" { type = string }
variable "private_ip" { type = string }
variable "target_server_id" { type = string }
variable "listen_port" { type = number }
variable "destination_port" { type = number }
variable "apache_port" { type = number }
variable "enable_https" { type = bool }
variable "certificate_id" {
  type    = string
  default = null
}
