data "cloudflare_account" "main" {
  account_id = local.secrets.account_id
}

resource "cloudflare_zone" "main" {
  name    = local.secrets.domain
  account = {
    id = data.cloudflare_account.main.id
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "home-k3s" {
  account_id = data.cloudflare_account.main.id
  config_src = "cloudflare"
  name       = local.secrets.sites[0]
}

data "cloudflare_dns_record" "sites" {
  for_each = nonsensitive(toset(local.secrets.sites))

  zone_id = cloudflare_zone.main.id
  filter = {
    name = {
      exact = "${each.key}.${local.secrets.domain}"
    }
    type = "A"
  }
}

resource "cloudflare_dns_record" "smtp2go" {
  for_each = nonsensitive(toset(keys(local.secrets.smtp2go_records)))

  content = local.secrets.smtp2go_records[each.key].content
  name    = local.secrets.smtp2go_records[each.key].name
  comment = "SMTP2GO configuration"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.main.id
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "github_pages_cv" {
  content = "andrasmaroy.github.io"
  name    = "cv.${local.secrets.domain}"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.main.id
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "pangolin_resources" {
  for_each = local.pangolin_records

  content = "${each.value}.cname.pangolin-ns.net"
  name    = "${each.key}.${local.secrets.domain}"
  comment = "Pangolin record"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.main.id
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "pangolin_acme" {
  for_each = local.pangolin_records

  content = "_acme-challenge.${each.value}.cname.pangolin-ns.net"
  name    = "_acme-challenge.${each.key}.${local.secrets.domain}"
  comment = "Pangolin ACME challenge"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.main.id
  settings = {
    flatten_cname = false
  }
}
