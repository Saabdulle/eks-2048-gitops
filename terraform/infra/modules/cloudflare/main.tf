terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}
resource "cloudflare_dns_record" "delegation" {
  for_each = {
    ns1 = 0
    ns2 = 1
    ns3 = 2
    ns4 = 3
  }

  zone_id = var.zone_id
  name    = var.subdomain
  type    = "NS"
  content = var.name_servers[each.value]
  ttl     = 300
}