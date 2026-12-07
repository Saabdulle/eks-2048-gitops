module "route53" {
  source      = "../infra/modules/route53"
  zone_name   = var.dns_zone_name
  create_zone = true
  ingress_load_balancer_dns_name = var.ingress_load_balancer_dns_name
  ingress_load_balancer_zone_id  = var.ingress_load_balancer_zone_id
}

module "cloudflare" {
  source       = "../infra/modules/cloudflare"
  zone_id      = var.cloudflare_zone_id
  subdomain    = var.dns_zone_name
  name_servers = module.route53.name_servers
}