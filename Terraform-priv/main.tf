module "network" {
  source = "./modules/network"

  network_name = "app-private-net"
  ip_range     = "10.0.0.0/16"
  labels = {
    env = "prod"
  }

  subnets = {
    app = {
      type         = "cloud"
      network_zone = var.network_zone
      ip_range     = "10.0.1.0/24"
    }
  }
}

data "hcloud_ssh_key" "existing" {
  fingerprint = "f3:68:6b:12:47:c9:81:41:96:eb:eb:80:d1:96:5f:bf" 
}

module "server" {
  source = "./modules/server"

  name         = "app-server-01"
  server_type  = var.server_type
  image        = var.image
  location     = var.location
  ssh_key_ids = [data.hcloud_ssh_key.existing.id]
  network_id   = module.network.network_id
  private_ip   = "10.0.1.10"
  subnet_ready = module.network.subnets["app"].id
  labels = {
    role = "app"
  }
}
