terraform {
  required_version = ">= 1.6.0"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.71"
    }
  }
}

provider "hcloud" {
  token = var.hcloud_token
}