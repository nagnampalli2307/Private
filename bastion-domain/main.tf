locals {
  location     = "hel1"
  image        = "ubuntu-24.04"
  server_type  = "cx23"
  network_cidr = "10.0.0.0/16"

  bastion_ip      = "10.0.1.10"
  app_ip          = "10.0.2.10"
  loadbalancer_ip = "10.0.3.10"
}

module "network" {
  source = "./modules/network"

  name_prefix       = var.name_prefix
  network_cidr      = local.network_cidr
  bastion_cidr      = "10.0.1.0/24"
  app_cidr          = "10.0.2.0/24"
  loadbalancer_cidr = "10.0.3.0/24"
  network_zone      = "eu-central"
  nat_gateway_ip    = local.bastion_ip
}

module "bastion" {
  source = "./modules/server"

  name         = "${var.name_prefix}-bastion"
  location     = local.location
  image        = local.image
  server_type  = local.server_type
  ssh_key_name = var.ssh_key_name
  private_ip   = local.bastion_ip
  subnet_id    = module.network.bastion_subnet_id
  ipv4_enabled = true
  ipv6_enabled = false
  user_data    = file("${path.module}/modules/server/templates/bastion-cloud-init.yaml")
  labels = {
    role        = "bastion"
    environment = "learning"
  }

  depends_on = [module.network]
}

module "app" {
  source = "./modules/server"

  name         = "${var.name_prefix}-app"
  location     = local.location
  image        = local.image
  server_type  = local.server_type
  ssh_key_name = var.ssh_key_name
  private_ip   = local.app_ip
  subnet_id    = module.network.app_subnet_id
  ipv4_enabled = false
  ipv6_enabled = false
  user_data    = file("${path.module}/modules/server/templates/app-cloud-init.yaml")
  labels = {
    role        = "app"
    environment = "learning"
  }

  depends_on = [module.network, module.bastion]
}

module "loadbalancer" {
  source = "./modules/loadbalancer"

  name               = "${var.name_prefix}-lb"
  location           = local.location
  load_balancer_type = "lb11"
  subnet_id          = module.network.loadbalancer_subnet_id
  private_ip         = local.loadbalancer_ip
  target_server_id   = module.app.id
  listen_port        = 80
  destination_port   = 80
  apache_port        = 8080
  enable_https       = var.enable_https
  certificate_id     = module.dns.certificate_id
}

module "dns" {
  source = "./modules/dns"

  domain             = var.domain
  load_balancer_ipv4 = module.loadbalancer.public_ipv4
  enable_https       = var.enable_https
}

module "firewall" {
  source = "./modules/firewall"

  name_prefix       = var.name_prefix
  admin_cidr        = var.admin_cidr
  bastion_ip        = local.bastion_ip
  load_balancer_ip  = local.loadbalancer_ip
}
