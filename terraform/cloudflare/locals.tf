locals {
  secrets = sensitive(yamldecode(nonsensitive(data.sops_file.secrets.raw)))
  pangolin_records = {
    "otr"    = "rqx8kwbwip203zr"
    "play"   = "azrznn7g78l8oy7"
    "photos" = "uc8n7jyeg9opinl"
    "vault"  = "0prmj7n1kn7vnkc"
  }
}
