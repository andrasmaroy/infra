terraform {
  required_providers {
    sops = {
      source  = "carlpett/sops"
      version = "1.4.1"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5"
    }
  }
  required_version = "~> 1.13.0"

  backend "kubernetes" {
    secret_suffix = "opentofu"
    namespace     = "networking"
    config_path   = "~/.kube/kubi.yaml"
  }
}

data "sops_file" "secrets" {
  source_file = "secrets.sops.yaml"
}

provider "cloudflare" {
  api_token = local.secrets.api_token
}
