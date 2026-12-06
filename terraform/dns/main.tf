module "route53" {
  source      = "../infra/modules/route53"
  zone_name   = var.dns_zone_name
  create_zone = true
}

module "cloudflare" {
  source       = "../infra/modules/cloudflare"
  zone_id      = var.cloudflare_zone_id
  subdomain    = var.dns_zone_name
  name_servers = module.route53.name_servers
}